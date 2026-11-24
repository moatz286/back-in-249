import 'package:flutter/material.dart';

/// The one consistent broken/loading-image treatment for post images.
/// `search_page.dart` and `bookmarks.dart` already independently agreed on
/// grey + `Icons.broken_image`; this aligns `card_image.dart` (which
/// previously used a differently-colored container with an inconsistent
/// icon) onto the same convention.
class PostImageFallback extends StatelessWidget {
  final double? width;
  final double? height;
  final bool isError;

  const PostImageFallback({
    super.key,
    this.width,
    this.height,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      color: isDark
          ? Colors.grey[800]
          : (isError ? Colors.grey[200] : Colors.grey[300]),
      alignment: Alignment.center,
      child: isError
          ? const Icon(Icons.broken_image, color: Colors.white54)
          : null,
    );
  }
}
