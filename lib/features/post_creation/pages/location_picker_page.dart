import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/map/map_constants.dart';

/// Full-screen map where the author taps to drop a pin. Pops with the chosen
/// [LatLng] (or null if dismissed).
class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, this.initial});
  final LatLng? initial;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.pickOnMap)),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _picked ?? kSudanCenter,
              initialZoom: _picked == null ? 5.5 : 11,
              onTap: (_, point) => setState(() => _picked = point),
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
          if (_picked == null)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(l.tapMapToPin, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed:
                _picked == null ? null : () => Navigator.pop(context, _picked),
            child: Text(l.confirmLocation),
          ),
        ),
      ),
    );
  }
}
