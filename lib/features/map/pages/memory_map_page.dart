import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/features/feed/providers/suggested_posts_provider.dart';
import 'package:back_in_249/features/map/map_constants.dart';
import 'package:back_in_249/models/post.dart';

/// Map of every loaded memory that has a pin (the user's feed plus public
/// posts from discovery). Tap a pin to preview the memory.
class MemoryMapPage extends ConsumerWidget {
  const MemoryMapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final feed = ref.watch(postProvider).postsFromFollowers;
    final discover = ref.watch(suggestedPostsProvider).posts;

    final seen = <String>{};
    final pinned = [...feed, ...discover]
        .where((p) => p.hasCoordinates && seen.add(p.id))
        .toList();

    final points =
        pinned.map((p) => LatLng(p.latitude!, p.longitude!)).toList();

    final MapOptions options;
    if (points.length >= 2) {
      options = MapOptions(
        initialCameraFit: CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(60),
            maxZoom: 12),
      );
    } else if (points.length == 1) {
      options = MapOptions(initialCenter: points.first, initialZoom: 10);
    } else {
      options = const MapOptions(initialCenter: kSudanCenter, initialZoom: 5.5);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.memoryMap)),
      body: Stack(
        children: [
          FlutterMap(
            options: options,
            children: [
              osmTileLayer(),
              MarkerLayer(
                markers: [
                  for (final p in pinned)
                    Marker(
                      point: LatLng(p.latitude!, p.longitude!),
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _preview(context, p),
                        child: const Icon(Icons.location_pin,
                            color: Colors.red, size: 44),
                      ),
                    ),
                ],
              ),
              osmAttribution(),
            ],
          ),
          if (pinned.isEmpty)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(l.noPinnedMemories, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _preview(BuildContext context, PostModel post) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 64,
              height: 64,
              child: CachedNetworkImage(
                imageUrl: post.image.first,
                fit: BoxFit.cover,
                memCacheWidth: 200,
              ),
            ),
          ),
          title: Text(post.location.isEmpty ? post.name : post.location,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle:
              Text(post.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.pop(ctx);
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => PostPage(post: post)));
          },
        ),
      ),
    );
  }
}
