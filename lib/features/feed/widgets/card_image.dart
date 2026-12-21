import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';
import 'package:back_in_249/core/widgets/post_image_fallback.dart';

/// Width / height of a post's image area in portrait and landscape.
///
/// The area is sized from the width it is given instead of a fixed pixel
/// height, so it is the same shape on every screen and never overflows. Every
/// post's image area is identical in size whatever the photo's own shape. The
/// whole photo is always shown (`BoxFit.contain`); any spare space is filled
/// with a blurred copy of the photo, so nothing is cropped.
///
/// 3:4 matches typical portrait phone photos, so they fill the area edge to
/// edge with no blurred bars (it was 4:5, which left bars and felt short).
const double kPostImageAspectPortrait = 3 / 4;
const double kPostImageAspectLandscape = 16 / 9;

/// The images of one post: a single photo, or a swipeable gallery with a page
/// counter and dots. The location (if any) sits on a soft gradient at the
/// bottom-left.
class PostImages extends StatefulWidget {
  final List<String> images;
  final String location;

  /// Read aloud by screen readers in place of the photo (e.g. the caption or
  /// "Photo by NAME").
  final String? description;

  /// Called on a double tap on the photo (the card uses it to add a heart).
  final VoidCallback? onDoubleTap;

  const PostImages(
      {super.key,
      required this.images,
      required this.location,
      this.description,
      this.onDoubleTap});

  @override
  State<PostImages> createState() => _PostImagesState();
}

class _PostImagesState extends State<PostImages> {
  int _page = 0;
  bool _heart = false;

  void _doubleTap() {
    widget.onDoubleTap?.call();
    setState(() => _heart = true);
    Future.delayed(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => _heart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final images = widget.images;
    final many = images.length > 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio:
              isLandscape ? kPostImageAspectLandscape : kPostImageAspectPortrait,
          child: GestureDetector(
            onDoubleTap: widget.onDoubleTap == null ? null : _doubleTap,
            child: Stack(
            fit: StackFit.expand,
            children: [
              if (images.isEmpty)
                const PostImageFallback(isError: true)
              else if (many)
                PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => _photo(images[i]),
                )
              else
                _photo(images.first),
              // Bottom shade so the location stays readable on any photo.
              if (widget.location.isNotEmpty)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 90,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                  ),
                ),
              if (widget.location.isNotEmpty)
                PositionedDirectional(
                  start: 12,
                  bottom: 10,
                  end: many ? 90 : 12,
                  child: IgnorePointer(child: _locationLabel(widget.location)),
                ),
              if (many) ...[
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_page + 1}/${images.length}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: 12,
                  bottom: 14,
                  child: IgnorePointer(child: _dots(images.length)),
                ),
              ],
              // Big heart that pops up on a double tap.
              Center(
                child: IgnorePointer(
                  child: AnimatedScale(
                    scale: _heart ? 1.0 : 0.4,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      opacity: _heart ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.favorite,
                          size: 110,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 16, color: Colors.black54)
                          ]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _photo(String url) => Semantics(
        image: true,
        label: [
          if ((widget.description ?? '').isNotEmpty) widget.description,
          if (widget.location.isNotEmpty) widget.location,
        ].join(', '),
        child: _photoStack(url),
      );

  Widget _photoStack(String url) => Stack(
        fit: StackFit.expand,
        children: [
          // Blurred copy of the photo fills the space the photo itself
          // doesn't, instead of plain bars.
          RepaintBoundary(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                memCacheWidth: 96,
                placeholder: (_, __) => const PostImageFallback(),
                errorWidget: (_, __, ___) =>
                    const PostImageFallback(isError: true),
              ),
            ),
          ),
          // The pinch overlay re-parents this child under the screen-sized
          // Overlay, where `double.infinity` would stretch it to the whole
          // screen (zoomed copy huge and shifted). Give it the card's exact
          // size so the zoomed copy starts precisely over the original.
          LayoutBuilder(
            builder: (context, box) => ZoomOverlay(
              twoTouchOnly: true,
              child: SizedBox(
                width: box.maxWidth,
                height: box.maxHeight,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  width: box.maxWidth,
                  height: box.maxHeight,
                  // The blurred copy behind shows while this fades in.
                  fadeInDuration: const Duration(milliseconds: 300),
                  fadeInCurve: Curves.easeOut,
                  memCacheWidth: 1440,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _locationLabel(String location) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: Colors.white, size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
              ),
            ),
          ),
        ],
      );

  Widget _dots(int count) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count && i < 8; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: i == _page ? 14 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == _page ? Colors.white : Colors.white54,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      );
}
