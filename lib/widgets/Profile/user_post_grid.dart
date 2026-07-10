import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/pages/post_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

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
      physics: const ClampingScrollPhysics(),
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
          return Container(color: Colors.grey[200]);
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
                placeholder: (_, __) => Container(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                ),
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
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
                const Positioned(
                  top: 5,
                  left: 5,
                  child: Icon(Icons.collections, color: Colors.white, size: 16),
                ),
              // Reactions badge (top-right)
              if (reactions > 0)
                Positioned(
                  top: 5,
                  right: 5,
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
                          fontSize: 11,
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
