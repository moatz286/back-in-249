import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../helpers/firestore_service.dart';
import '../l10n/app_localizations.dart';
import '../models/post.dart';
import '../providers/bookmark_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/shimmer_box.dart';
import 'post_page.dart';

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
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: theme.primaryColor),
                  const SizedBox(height: 12),
                  Text('${local.error}: ${snapshot.error}',
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: Text(local.retry),
                  ),
                ],
              ),
            );
          }

          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border,
                      size: 64, color: theme.primaryColor.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text(local.noBookmarks,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: theme.primaryColor)),
                ],
              ),
            );
          }

          return RefreshIndicator(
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
                placeholder: (_, __) => Container(
                  height: 160,
                  color: themeState.isDarkMode
                      ? Colors.grey[800]
                      : Colors.grey[300],
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 160,
                  color: themeState.isDarkMode
                      ? Colors.grey[800]
                      : Colors.grey[200],
                  child: const Icon(Icons.broken_image, color: Colors.white54),
                ),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
              // Bookmark remove button (top-right)
              Positioned(
                top: 6,
                right: 6,
                child: _BookmarkBadge(
                  postId: post.id,
                  userId: widget.userId,
                  onRemoved: _reload,
                ),
              ),
              // Reactions badge (top-left)
              if (post.totalReactions > 0)
                Positioned(
                  top: 6,
                  left: 6,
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
                              fontSize: 11,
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
                                        fontSize: 8, color: Colors.white),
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
                                  fontSize: 11,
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
                              color: Colors.white70, fontSize: 10),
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
