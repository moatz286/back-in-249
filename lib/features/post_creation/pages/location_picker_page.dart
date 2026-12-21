import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/map/map_constants.dart';
import 'package:back_in_249/features/map/services/place_search.dart';

final placeSearchProvider = Provider<PlaceSearch>((ref) => PlaceSearch());

/// What [LocationPickerPage] returns: the pin, and the place's name when it
/// was picked from search (a pin dropped by hand has no name).
@immutable
class PickedPlace {
  const PickedPlace(this.point, {this.name});
  final LatLng point;
  final String? name;
}

/// Full-screen map to choose where a memory happened: search for a place by
/// name, or tap the map to drop a pin. Pops with a [PickedPlace] (or null if
/// dismissed).
class LocationPickerPage extends ConsumerStatefulWidget {
  const LocationPickerPage({super.key, this.initial});
  final LatLng? initial;

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  final _map = MapController();
  final _query = TextEditingController();
  final _focus = FocusNode();

  LatLng? _picked;
  String? _pickedName;

  List<PlaceResult>? _results;
  bool _searching = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.length < 2 || _searching) return;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _searching = true;
      _failed = false;
    });
    try {
      final results =
          await ref.read(placeSearchProvider).search(q, lang: lang);
      if (mounted) setState(() => _results = results);
    } catch (e) {
      debugPrint('Place search failed: $e');
      if (mounted) {
        setState(() {
          _results = null;
          _failed = true;
        });
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _choose(PlaceResult place) {
    _focus.unfocus();
    setState(() {
      _picked = place.point;
      _pickedName = place.name;
      _results = null;
      _query.text = place.name;
    });
    _map.move(place.point, place.zoom);
  }

  void _clearSearch() {
    _query.clear();
    setState(() {
      _results = null;
      _failed = false;
    });
  }

  Widget _searchBox(AppLocalizations l, ThemeData theme) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('place-search-field'),
            controller: _query,
            focusNode: _focus,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.searchPlacesHint,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : _query.text.isEmpty
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l.searchPlacesHint,
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: _search,
                            ),
                            IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .deleteButtonTooltip,
                              icon: const Icon(Icons.close),
                              onPressed: _clearSearch,
                            ),
                          ],
                        ),
            ),
          ),
          if (_failed || (_results != null && _results!.isEmpty))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                _failed ? l.searchPlacesFailed : l.searchPlacesNone,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          if (_results != null && _results!.isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 6),
                itemCount: _results!.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final r = _results![i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined),
                    title: Text(r.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: r.detail.isEmpty
                        ? null
                        : Text(r.detail,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => _choose(r),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final showingResults = _results != null || _failed;
    return Scaffold(
      appBar: AppBar(title: Text(l.pickOnMap)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _picked ?? kSudanCenter,
              initialZoom: _picked == null ? 5.5 : 11,
              onTap: (_, point) {
                _focus.unfocus();
                setState(() {
                  _picked = point;
                  // A hand-placed pin is no longer the searched place.
                  _pickedName = null;
                  _results = null;
                  _failed = false;
                });
              },
            ),
            children: [
              osmTileLayer(),
              if (_picked != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _picked!,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_pin,
                        color: Colors.red, size: 44),
                  ),
                ]),
              osmAttribution(),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _searchBox(l, theme),
                if (_picked == null && !showingResults) ...[
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(l.tapMapToPin, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: _picked == null
                ? null
                : () => Navigator.pop(
                    context, PickedPlace(_picked!, name: _pickedName)),
            child: Text(l.confirmLocation),
          ),
        ),
      ),
    );
  }
}
