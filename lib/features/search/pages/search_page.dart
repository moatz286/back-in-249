import 'dart:async';

import 'package:back_in_249/models/post_filter.dart';
import 'package:back_in_249/features/feed/widgets/post_filter_sheet.dart';
import 'package:back_in_249/features/map/pages/memory_map_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/features/profile/widgets/follow_button.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/models/dirction.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/providers/suggested_posts_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/profile/providers/user_discovery_provider.dart';
import 'package:back_in_249/core/utils/capitlize_name.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';
import 'package:back_in_249/core/widgets/post_image_fallback.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  bool _isShowUsers = false;
  // false: the box searches people; true: it searches memories (place/caption).
  bool _postsMode = false;
  String _query = '';
  final FocusNode _focusNode = FocusNode();
  // Explicit controller instead of TextFormField's implicit internal one --
  // when _isShowUsers flips and the AppBar's bottom (TabBar) is added or
  // removed, the title subtree gets rebuilt in a way that can drop an
  // internally-managed controller's text and focus. Owning the controller
  // in State keeps the typed text stable across that rebuild.
  final TextEditingController _searchController = TextEditingController();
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
    final mode =
        _tabController.index == 0 ? PostSortMode.trending : PostSortMode.recent;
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
      final wasFocused = _focusNode.hasFocus;
      ref.read(userDiscoveryProvider.notifier).searchUsers(text);
      setState(() => _isShowUsers = true);
      // Safety net: if the switch to the results view knocked focus off
      // the field (e.g. via the body/bottom swap), put it back so the
      // keyboard doesn't dismiss out from under the user mid-type.
      if (wasFocused) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_focusNode.hasFocus) _focusNode.requestFocus();
        });
      }
    });
  }

  @override
  void dispose() {
    _isInitialized = false;
    _debounceTimer?.cancel();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _focusNode.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final userState = ref.watch(userDiscoveryProvider);

    return GestureDetector(
      onTap: () => _focusNode.unfocus(),
      child: Scaffold(
        backgroundColor: theme.cardColor,
        appBar: AppBar(
          backgroundColor: theme.cardColor,
          // Sand/dark-surface bar: icons and status bar must contrast with it
          // (the app theme's AppBar defaults are light-on-teal).
          actionsIconTheme: IconThemeData(color: theme.textTheme.bodyLarge?.color),
          systemOverlayStyle: theme.brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          actions: [
            IconButton(
              tooltip: localizations?.filter ?? 'Filter',
              icon: Icon(
                Icons.tune,
                color: ref.watch(searchFilterProvider).isActive
                    ? theme.primaryColor
                    : null,
              ),
              onPressed: () => showPostFilterSheet(
                context,
                initial: ref.read(searchFilterProvider),
                suggestions:
                    commonLocations(ref.read(suggestedPostsProvider).posts),
                onApply: (f) =>
                    ref.read(searchFilterProvider.notifier).state = f,
              ),
            ),
            IconButton(
              tooltip: localizations?.memoryMap ?? 'Map',
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MemoryMapPage())),
            ),
          ],
          title: Padding(
            padding: const EdgeInsets.all(8),
            child: TextFormField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: _postsMode
                    ? (localizations?.searchForPosts ?? 'Search memories')
                    : (localizations?.searchForUsers ?? 'Search for users'),
                hintStyle: TextStyle(color: theme.primaryColor),
                prefixIcon: Icon(Icons.search, color: theme.primaryColor),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: AppLocalizations.of(context)!.a11yClear,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _debounceTimer?.cancel();
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _isShowUsers = false;
                          });
                        },
                      ),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                filled: true,
                fillColor: theme.inputDecorationTheme.fillColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onTap: () => _focusNode.requestFocus(),
              onChanged: (text) {
                setState(() => _query = text); // refresh clear button + posts
                if (text.isEmpty) {
                  // Cancel any pending debounced search from a keystroke
                  // typed just before this clear -- otherwise it fires
                  // ~300ms later with the stale query, searches for it,
                  // and flips back to showing results for text that's no
                  // longer in the (now empty-looking) field.
                  _debounceTimer?.cancel();
                  if (!mounted) return;
                  setState(() => _isShowUsers = false);
                } else if (_postsMode) {
                  _debounceTimer?.cancel();
                  setState(() => _isShowUsers = false);
                } else {
                  _debounceSearch(text);
                }
              },
            ),
          ),
          // Always a PreferredSize wrapping a TabBar that stays mounted
          // (Visibility with maintainState) rather than swapping `bottom`
          // between a TabBar and null -- that swap was changing the
          // AppBar's structure on every keystroke (as soon as the 300ms
          // debounce landed a result) and knocking focus off the search
          // field, dismissing the keyboard mid-type.
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(_isShowUsers ? 0 : 48),
            child: Visibility(
              visible: !_isShowUsers,
              maintainState: true,
              maintainAnimation: true,
              child: TabBar(
                controller: _tabController,
                tabs: [
                  Tab(
                      icon: const Icon(Icons.local_fire_department),
                      text: localizations?.searchTrending ?? 'Trending'),
                  Tab(
                      icon: const Icon(Icons.access_time_outlined),
                      text: localizations?.searchRecent ?? 'Recent'),
                ],
                indicatorColor: theme.primaryColor,
                labelColor: theme.primaryColor,
                unselectedLabelColor: theme.textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            if (_query.isNotEmpty) _buildModeToggle(localizations),
            Expanded(
              child: _isShowUsers
                  ? _buildUserList(userState, theme, themeState)
                  : _buildPostGrid(theme, themeState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle(AppLocalizations? l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l?.searchUsersTab ?? 'Users'),
            selected: !_postsMode,
            onSelected: (_) {
              setState(() => _postsMode = false);
              if (_query.isNotEmpty) _debounceSearch(_query);
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: Text(l?.searchPostsTab ?? 'Posts'),
            selected: _postsMode,
            onSelected: (_) => setState(() {
              _postsMode = true;
              _isShowUsers = false;
            }),
          ),
        ],
      ),
    );
  }

  // ── Post Grid ──────────────────────────────────────────────────────────────

  Widget _buildPostGrid(ThemeData theme, ThemeState themeState) {
    final state = ref.watch(suggestedPostsProvider);

    if (state.isLoading) return _buildShimmerGrid(themeState);

    final filter = ref.watch(searchFilterProvider);
    final q = _postsMode ? _query.trim().toLowerCase() : '';
    final visible = filter.apply(state.posts).where((p) {
      if (q.isEmpty) return true;
      return p.location.toLowerCase().contains(q) ||
          p.caption.toLowerCase().contains(q) ||
          p.name.toLowerCase().contains(q) ||
          p.handler.toLowerCase().contains(q);
    }).toList();

    if (state.posts.isNotEmpty && visible.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.filter_alt_off_outlined,
        title: AppLocalizations.of(context)!.noPostsMatchFilter,
        action: filter.isActive
            ? TextButton(
                onPressed: () => ref.read(searchFilterProvider.notifier).state =
                    const PostFilter(),
                child: Text(AppLocalizations.of(context)!.clearFilters),
              )
            : null,
      );
    }

    if (state.posts.isEmpty) {
      final message =
          AppLocalizations.of(context)?.postNotFound ?? 'No posts found';
      if (state.error != null) {
        return ErrorStateWidget(
          message: message,
          onRetry: () => ref.read(suggestedPostsProvider.notifier).refresh(),
        );
      }
      return EmptyStateWidget(icon: Icons.search_off, title: message);
    }

    return RefreshIndicator.adaptive(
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
          gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2),
          // Append 2 shimmer tiles at the bottom while paginating
          itemCount: visible.length + (state.isLoadingMore ? 2 : 0),
          itemBuilder: (context, index) {
            if (index >= visible.length) {
              return _ShimmerTile(
                height: index.isEven ? 180 : 140,
                isDark: themeState.isDarkMode,
              );
            }
            return _buildPostTile(visible[index], themeState);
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
                placeholder: (_, __) => const PostImageFallback(height: 160),
                errorWidget: (_, __, ___) =>
                    const PostImageFallback(height: 160, isError: true),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
              // Reactions badge
              if (post.totalReactions > 0)
                PositionedDirectional(
                  top: 6,
                  end: 6,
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
                      UserAvatar(
                        profilePicUrl: post.profilePicUrl,
                        name: post.name,
                        radius: 10,
                        backgroundColor: Colors.white24,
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
        gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2),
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
      UserDiscoveryState userState, ThemeData theme, ThemeState themeState) {
    if (userState.isLoading && userState.searchResults.isEmpty) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (userState.searchResults.isEmpty) {
      return EmptyStateWidget(
          icon: Icons.person_search_outlined,
          title:
              AppLocalizations.of(context)?.noUsersFound ?? 'No users found');
    }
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
              leading: UserAvatar(
                profilePicUrl: user.profilePicUrl,
                name: user.name,
                backgroundColor: themeState.isDarkMode
                    ? Colors.white38
                    : theme.appBarTheme.backgroundColor,
              ),
              trailing: FollowButton(userId: user.id, displayName: user.name),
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
