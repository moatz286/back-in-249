import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/widgets/post_image_fallback.dart';

class UserPostsGrid extends StatelessWidget {
  final List<Map<String, dynamic>> userPosts;
  final double availableHeight;
  final String userId;

  const UserPostsGrid({
    super.key,
    required this.availableHeight,
    required this.userPosts,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final reversedPosts = userPosts.reversed.toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: reversedPosts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 1,
        mainAxisSpacing: 1,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) {
        final postData = reversedPosts[index];
        final images = List<String>.from(postData['image'] ?? []);
        final reactions = (postData['totalReactions'] as int?) ?? 0;
        final hasMultipleImages = images.length > 1;

        if (images.isEmpty) {
          return const PostImageFallback();
        }

        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PostPage(post: PostModel.fromMap(postData)),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Post thumbnail
              CachedNetworkImage(
                imageUrl: images[0],
                memCacheWidth: 400,
                fadeInDuration: const Duration(milliseconds: 250),
                placeholder: (_, __) => const PostImageFallback(),
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) =>
                    const PostImageFallback(isError: true),
              ),
              // Dark scrim for badge readability
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0x55000000), Colors.transparent],
                  ),
                ),
              ),
              // Multi-image indicator (top-left)
              if (hasMultipleImages)
                const PositionedDirectional(
                  top: 5,
                  start: 5,
                  child: Icon(Icons.collections, color: Colors.white, size: 16),
                ),
              // Reactions badge (top-right)
              if (reactions > 0)
                PositionedDirectional(
                  top: 5,
                  end: 5,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite,
                          color: Colors.redAccent, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        _formatCount(reactions),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                                color: Colors.black54,
                                offset: Offset(0, 1),
                                blurRadius: 2)
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
