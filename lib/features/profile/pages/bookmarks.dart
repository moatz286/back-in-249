import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:back_in_249/data/remote/firestore_service.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/profile/providers/bookmark_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/widgets/shimmer_box.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';
import 'package:back_in_249/core/widgets/post_image_fallback.dart';

class Bookmarks extends ConsumerStatefulWidget {
  final String userId;
  const Bookmarks({super.key, required this.userId});

  @override
  ConsumerState<Bookmarks> createState() => _BookmarksState();
}

class _BookmarksState extends ConsumerState<Bookmarks> {
  late Future<List<PostModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadBookmarks();
  }

  Future<List<PostModel>> _loadBookmarks() async {
    final service = FirestoreService();
    final ids = await service.getUserBookmarkedPosts(widget.userId);
    return service.getPostsByIds(ids);
  }

  void _reload() => setState(() => _future = _loadBookmarks());

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final local = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(local.bookmarks),
        centerTitle: true,
      ),
      body: FutureBuilder<List<PostModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerGrid();
          }
          if (snapshot.hasError) {
            return ErrorStateWidget(
              message: local.error,
              onRetry: _reload,
              retryLabel: local.retry,
            );
          }

          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.bookmark_border,
              title: local.noBookmarks,
            );
          }

          return RefreshIndicator.adaptive(
            onRefresh: () async => _reload(),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: MasonryGridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                addRepaintBoundaries: true,
                cacheExtent: 500,
                gridDelegate:
                    const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2),
                itemCount: posts.length,
                itemBuilder: (context, index) =>
                    _buildPostTile(posts[index], themeState),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostTile(PostModel post, ThemeState themeState) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PostPage(post: post)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              // Post image
              CachedNetworkImage(
                imageUrl: post.image[0],
                memCacheWidth: 400,
                maxWidthDiskCache: 400,
                fadeInDuration: const Duration(milliseconds: 250),
                placeholder: (_, __) => const PostImageFallback(height: 160),
                errorWidget: (_, __, ___) =>
                    const PostImageFallback(height: 160, isError: true),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
              // Bookmark remove button (top-right)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: _BookmarkBadge(
                  postId: post.id,
                  userId: widget.userId,
                  onRemoved: _reload,
                ),
              ),
              // Reactions badge (top-left)
              if (post.totalReactions > 0)
                PositionedDirectional(
                  top: 6,
                  start: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite,
                            color: Colors.redAccent, size: 11),
                        const SizedBox(width: 3),
                        Text(
                          _formatCount(post.totalReactions),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              // Author + caption gradient overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xCC000000), Colors.transparent],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: Colors.white24,
                            backgroundImage: post.profilePicUrl.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    post.profilePicUrl)
                                : null,
                            child: post.profilePicUrl.isEmpty
                                ? Text(
                                    post.name.isNotEmpty
                                        ? post.name[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.white),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              post.name.isNotEmpty
                                  ? post.name
                                  : '@${post.handler}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (post.caption.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          post.caption,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: MasonryGridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
            const SliverSimpleGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: 8,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.all(4),
          child: ShimmerBox(height: i % 3 == 0 ? 200 : 150),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

/// Animated bookmark button that removes the post from bookmarks and
/// triggers a list reload in the parent.
class _BookmarkBadge extends ConsumerWidget {
  const _BookmarkBadge({
    required this.postId,
    required this.userId,
    required this.onRemoved,
  });

  final String postId;
  final String userId;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        await ref.read(bookmarkProvider(postId).notifier).toggleBookmark(userId);
        onRemoved();
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.bookmark, color: Colors.white, size: 16),
      ),
    );
  }
}
