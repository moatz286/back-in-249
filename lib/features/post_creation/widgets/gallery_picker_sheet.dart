import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:back_in_249/features/post_creation/services/photo_metadata.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/post_creation/providers/album_provider.dart';
import 'package:back_in_249/features/post_creation/providers/image_selection_provider.dart';

/// Photo picker bottom sheet: album chips, a lazily paged thumbnail grid and a
/// Done button. Opens at ~92% height and keeps its own scrolling so the chip
/// row, grid and button all fit inside the sheet.
Future<void> showGalleryPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.92,
    ),
    builder: (_) => const _GallerySheet(),
  );
}

class _GallerySheet extends ConsumerStatefulWidget {
  const _GallerySheet();

  @override
  ConsumerState<_GallerySheet> createState() => _GallerySheetState();
}

class _GallerySheetState extends ConsumerState<_GallerySheet> {
  final ScrollController _grid = ScrollController();
  final Map<String, GlobalKey> _chipKeys = {};

  @override
  void initState() {
    super.initState();
    _grid.addListener(() {
      if (_grid.hasClients &&
          _grid.position.pixels >= _grid.position.maxScrollExtent - 600) {
        ref.read(albumProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _grid.dispose();
    super.dispose();
  }

  void _revealChip(AssetPathEntity album) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _chipKeys[album.id]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.5, duration: const Duration(milliseconds: 250));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final album = ref.watch(albumProvider);
    final selection = ref.watch(imageSelectorProvider);

    if (!album.isAuth) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.albumPermissionDenied,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(albumProvider.notifier).requestPermission(),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l.galleryAllowAccess),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: PhotoManager.openSetting,
              child: Text(l.openSettings),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(l.galleryTitle, style: theme.textTheme.titleLarge),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                    '${l.galleryDone} (${selection.selectedImagesMap.length}/8)'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: album.albums.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final a = album.albums[i] as AssetPathEntity;
              final key = _chipKeys.putIfAbsent(a.id, GlobalKey.new);
              return ChoiceChip(
                key: key,
                label: Text(a.name),
                selected: identical(a, album.selectedAlbum),
                onSelected: (_) async {
                  if (_grid.hasClients) _grid.jumpTo(0);
                  await ref.read(albumProvider.notifier).selectAlbum(a);
                  _revealChip(a);
                },
              );
            },
          ),
        ),
        if (album.isLoading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: album.assets.isEmpty && !album.isLoading
              ? Center(child: Text(l.galleryEmpty))
              : GridView.builder(
                  controller: _grid,
                  padding: EdgeInsets.fromLTRB(2, 2, 2,
                      2 + MediaQuery.of(context).padding.bottom),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  itemCount: album.assets.length + (album.isLoadingMore ? 3 : 0),
                  itemBuilder: (context, index) {
                    if (index >= album.assets.length) {
                      return const ColoredBox(color: Color(0x11000000));
                    }
                    final asset = album.assets[index] as AssetEntity;
                    return _AssetTile(
                      key: ValueKey(asset.id),
                      asset: asset,
                      order: _orderOf(selection, asset.id),
                      disabled: selection.isMaxImagesReached() &&
                          !selection.isImageSelected(asset.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  int _orderOf(ImageSelectorState s, String id) =>
      s.selectedImagesMap.toList().indexWhere((m) => m.containsKey(id)) + 1;
}

/// Small LRU of decoded thumbnail bytes so scrolling back never reloads.
class _ThumbCache {
  static const int _max = 300;
  static final LinkedHashMap<String, Uint8List> _map = LinkedHashMap();

  static Uint8List? get(String id) {
    final v = _map.remove(id);
    if (v != null) _map[id] = v;
    return v;
  }

  static void put(String id, Uint8List bytes) {
    _map.remove(id);
    _map[id] = bytes;
    while (_map.length > _max) {
      _map.remove(_map.keys.first);
    }
  }
}

class _AssetTile extends ConsumerStatefulWidget {
  const _AssetTile(
      {super.key,
      required this.asset,
      required this.order,
      required this.disabled});

  final AssetEntity asset;
  final int order; // 1-based position in the selection, 0 = not selected
  final bool disabled;

  @override
  ConsumerState<_AssetTile> createState() => _AssetTileState();
}

class _AssetTileState extends ConsumerState<_AssetTile> {
  Uint8List? _bytes;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _bytes = _ThumbCache.get(widget.asset.id);
    if (_bytes == null) _load();
  }

  Future<void> _load() async {
    final data = await widget.asset
        .thumbnailDataWithSize(const ThumbnailSize.square(220), quality: 70);
    if (data == null) return;
    _ThumbCache.put(widget.asset.id, data);
    if (mounted) setState(() => _bytes = data);
  }

  Future<void> _toggle() async {
    if (_picking) return;
    final notifier = ref.read(imageSelectorProvider.notifier);
    if (widget.order > 0) {
      // Already selected: deselect without touching the file again.
      notifier.toggleImage(widget.asset.id, XFile(''));
      return;
    }
    if (widget.disabled) return;
    setState(() => _picking = true);
    try {
      final file = await widget.asset.file;
      if (file != null) {
        final meta = await PhotoMeta.fromAsset(widget.asset, file: file);
        notifier.toggleImage(widget.asset.id, XFile(file.path), meta: meta);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.order > 0;
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: _toggle,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: _bytes == null ? 0 : (widget.disabled ? 0.4 : 1),
            child: _bytes == null
                ? const SizedBox.shrink()
                : Image.memory(_bytes!,
                    fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: 220),
          ),
          if (_bytes == null) const ColoredBox(color: Color(0x14000000)),
          if (selected)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: primary, width: 3),
                color: primary.withValues(alpha: 0.12),
              ),
            ),
          PositionedDirectional(
            top: 6,
            end: 6,
            child: selected
                ? CircleAvatar(
                    radius: 11,
                    backgroundColor: primary,
                    child: Text('${widget.order}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  )
                : const Icon(Icons.radio_button_unchecked,
                    color: Colors.white, size: 22),
          ),
          if (_picking)
            const Center(
                child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2))),
        ],
      ),
    );
  }
}
