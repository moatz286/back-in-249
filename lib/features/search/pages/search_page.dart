import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'post_page.dart';
import 'profile.dart';
import '../l10n/app_localizations.dart';
import '../models/dirction.dart';
import '../models/post.dart';
import '../providers/suggested_posts_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../utils/capitlize_name.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  bool _isShowUsers = false;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  late final TabController _tabController;
  Timer? _debounceTimer;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isInitialized = true;
    });
    _scrollController.addListener(_onScroll);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    final mode = _tabController.index == 0
        ? PostSortMode.trending
        : PostSortMode.recent;
    ref.read(suggestedPostsProvider.notifier).setSortMode(mode);
  }

  void _onScroll() {
    if (!_isInitialized) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(suggestedPostsProvider.notifier).loadMore();
    }
  }

  void _debounceSearch(String text) {
    if (!_isInitialized) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || !_isInitialized) return;
      ref.read(userProvider.notifier).searchUsers(text);
      setState(() => _isShowUsers = true);
    });
  }

  @override
  void dispose() {
    _isInitialized = false;
    _debounceTimer?.cancel();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final userState = ref.watch(userProvider);

    return GestureDetector(
      onTap: () => _focusNode.unfocus(),
      child: Scaffold(
        backgroundColor: theme.cardColor,
        appBar: AppBar(
          backgroundColor: theme.cardColor,
          title: Padding(
            padding: const EdgeInsets.all(8),
            child: TextFormField(
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: localizations?.searchForUsers ?? 'Search for users',
                hintStyle: TextStyle(color: theme.primaryColor),
                filled: true,
                fillColor: theme.inputDecorationTheme.fillColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onTap: () => _focusNode.requestFocus(),
              onChanged: (text) {
                if (text.isEmpty) {
                  if (!mounted) return;
                  setState(() => _isShowUsers = false);
                } else {
                  _debounceSearch(text);
                }
              },
            ),
          ),
          bottom: _isShowUsers
              ? null
              : TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(icon: Icon(Icons.local_fire_department), text: 'Trending'),
                    Tab(icon: Icon(Icons.access_time_outlined), text: 'Recent'),
                  ],
                  indicatorColor: theme.primaryColor,
                  labelColor: theme.primaryColor,
                  unselectedLabelColor: theme.textTheme.bodyMedium?.color,
                ),
        ),
        body: _isShowUsers
            ? _buildUserList(userState, theme, themeState)
            : _buildPostGrid(theme, themeState),
      ),
    );
  }

  // ── Post Grid ──────────────────────────────────────────────────────────────

  Widget _buildPostGrid(ThemeData theme, ThemeState themeState) {
    final state = ref.watch(suggestedPostsProvider);

    if (state.isLoading) return _buildShimmerGrid(themeState);

    if (state.posts.isEmpty) {
      if (state.error != null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.primaryColor),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)?.postNotFound ?? 'No posts found',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(suggestedPostsProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      return Center(
        child: Text(
          AppLocalizations.of(context)?.postNotFound ?? 'No posts found',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async =>
          ref.read(suggestedPostsProvider.notifier).refresh(),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: MasonryGridView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          addAutomaticKeepAlives: false,
          addRepaintBoundaries: true,
          cacheExtent: 500,
          gridDelegate:
              const SliverSimpleGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
          // Append 2 shimmer tiles at the bottom while paginating
          itemCount: state.posts.length + (state.isLoadingMore ? 2 : 0),
          itemBuilder: (context, index) {
            if (index >= state.posts.length) {
              return _ShimmerTile(
                height: index.isEven ? 180 : 140,
                isDark: themeState.isDarkMode,
              );
            }
            return _buildPostTile(state.posts[index], themeState);
          },
        ),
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
                fadeInCurve: Curves.easeIn,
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
              // Reactions badge
              if (post.totalReactions > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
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
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // Author gradient overlay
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
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.white24,
                        backgroundImage: post.profilePicUrl.isNotEmpty
                            ? CachedNetworkImageProvider(post.profilePicUrl)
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
                          post.name.isNotEmpty ? post.name : '@${post.handler}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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

  // ── Shimmer skeleton grid shown on initial load ────────────────────────────

  Widget _buildShimmerGrid(ThemeState themeState) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: MasonryGridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
            const SliverSimpleGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
        itemCount: 10,
        itemBuilder: (_, i) => _ShimmerTile(
          height: i % 3 == 0 ? 200 : 150,
          isDark: themeState.isDarkMode,
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }

  // ── User search list ───────────────────────────────────────────────────────

  Widget _buildUserList(
      UserState userState, ThemeData theme, ThemeState themeState) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: userState.searchResults.length,
          itemBuilder: (context, index) {
            final user = userState.searchResults[index];
            return ListTile(
              title: Text(
                capitalizeName(user.name),
                style: theme.textTheme.bodyLarge
                    ?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                textAlign: AppDirection.textAlign(context),
                textDirection:
                    AppDirection.textDirection(context) as TextDirection?,
              ),
              subtitle: Text(
                "@${user.handler}",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: themeState.isDarkMode
                      ? Colors.white70
                      : theme.primaryColor,
                ),
                textAlign: AppDirection.textAlign(context),
                textDirection:
                    AppDirection.textDirection(context) as TextDirection?,
              ),
              leading: CircleAvatar(
                backgroundColor: themeState.isDarkMode
                    ? Colors.white38
                    : theme.appBarTheme.backgroundColor,
                backgroundImage: user.profilePicUrl.isNotEmpty
                    ? CachedNetworkImageProvider(user.profilePicUrl)
                    : null,
                child: user.profilePicUrl.isEmpty
                    ? Text(
                        user.name.isNotEmpty
                            ? user.name.substring(0, 1).toUpperCase()
                            : "?",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ProfilePage(key: ValueKey(user.id), userId: user.id),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Shimmer tile widget ────────────────────────────────────────────────────────

class _ShimmerTile extends StatefulWidget {
  const _ShimmerTile({required this.height, required this.isDark});
  final double height;
  final bool isDark;

  @override
  State<_ShimmerTile> createState() => _ShimmerTileState();
}

class _ShimmerTileState extends State<_ShimmerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        height: widget.height,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Color.lerp(
            widget.isDark ? Colors.grey[800]! : Colors.grey[300]!,
            widget.isDark ? Colors.grey[700]! : Colors.grey[200]!,
            _controller.value,
          ),
        ),
      ),
    );
  }
}
