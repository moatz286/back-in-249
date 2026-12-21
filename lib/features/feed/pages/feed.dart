import 'package:back_in_249/models/post_filter.dart';
import 'package:back_in_249/features/feed/widgets/post_filter_sheet.dart';
import 'package:back_in_249/features/map/pages/memory_map_page.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/feed/widgets/post_card.dart';
import 'package:back_in_249/features/feed/widgets/native_ad_card.dart';
import 'package:back_in_249/features/feed/widgets/follow_suggestions_strip.dart';
import 'package:back_in_249/features/profile/providers/muted_users_provider.dart';
import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';
import 'package:back_in_249/core/widgets/shimmer_box.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';

class Feed extends ConsumerStatefulWidget {
  final String currentUserId;

  const Feed({super.key, required this.currentUserId});

  @override
  ConsumerState<Feed> createState() => _FeedState();
}

class _FeedState extends ConsumerState<Feed>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch posts when the widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(postProvider.notifier).fetchPosts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final postState = ref.watch(postProvider);
    // Rebuild when the theme toggles; the wallpaper reads it from Theme.
    ref.watch(themeProvider);
    final filter = ref.watch(feedFilterProvider);

    return Scaffold(
      backgroundColor: SudanWallpaper.backgroundOf(context),
      body: SudanWallpaper(
        child: RefreshIndicator.adaptive(
          onRefresh: () async {
            if (mounted) {
              ref.invalidate(feedSuggestionsProvider);
              await ref.read(postProvider.notifier).fetchPosts();
            }
          },
          child: SafeArea(
            child: Column(
              children: [
                _buildFilterBar(postState, filter),
                Expanded(
                  child: (postState.isLoading || !postState.hasLoaded) &&
                          postState.postsFromFollowers.isEmpty
                      ? _buildLoadingIndicator()
                      : _buildPostList(postState, filter),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildLoadingIndicator() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (_, __) => const ShimmerPostCard(),
    );
  }

  Widget _buildFilterBar(PostState postState, PostFilter filter) {
    final l = AppLocalizations.of(context)!;
    void setFilter(PostFilter f) =>
        ref.read(feedFilterProvider.notifier).state = f;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    avatar: const Icon(Icons.tune, size: 18),
                    label: Text(l.filter),
                    selected: filter.isActive,
                    onSelected: (_) => showPostFilterSheet(
                      context,
                      initial: filter,
                      suggestions:
                          commonLocations(postState.postsFromFollowers),
                      onApply: setFilter,
                    ),
                  ),
                  if (filter.location.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    InputChip(
                      label: Text(filter.location.trim()),
                      onDeleted: () => setFilter(filter.copyWith(location: '')),
                    ),
                  ],
                  if (filter.range != null) ...[
                    const SizedBox(width: 8),
                    InputChip(
                      label: Text(formatRange(filter.range!)),
                      onDeleted: () =>
                          setFilter(filter.copyWith(clearRange: true)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l.memoryMap,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const MemoryMapPage())),
          ),
        ],
      ),
    );
  }

  Widget _buildPostList(PostState postState, PostFilter filter) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    if (postState.postsFromFollowers.isEmpty) {
      if (postState.errorMessage.isNotEmpty) {
        return _buildErrorMessage(postState.errorMessage);
      }
      return _buildNoPostsMessage();
    }

    // Interleave a native ad after every [_adInterval] posts. Slot layout
    // for interval 8: posts 0-7, ad, posts 8-15, ad, ... -- no ad is shown
    // until there's a full group of posts first, and never after the very
    // last post if the final group is partial.
    final muted = ref.watch(mutedUsersProvider);
    final posts = filter
        .apply(postState.postsFromFollowers)
        .where((p) => !muted.contains(p.userId))
        .toList();
    if (posts.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.filter_alt_off_outlined,
        title: AppLocalizations.of(context)!.noPostsMatchFilter,
        action: TextButton(
          onPressed: () =>
              ref.read(feedFilterProvider.notifier).state = const PostFilter(),
          child: Text(AppLocalizations.of(context)!.clearFilters),
        ),
      );
    }

    const adInterval = 8;
    final postCount = posts.length;
    final adCount = NativeAdCard.enabled ? postCount ~/ adInterval : 0;
    // One "People you may know / Follow back" carousel after the 3rd post.
    final stripIndex = postCount < 3 ? postCount : 3;
    final hasMore = postState.hasMore;
    final itemCount = postCount + adCount + 1 + (hasMore ? 1 : 0);

    return ListView.builder(
      itemCount: itemCount,
      controller: _scrollController,
      itemBuilder: (context, rawIndex) {
        if (hasMore && rawIndex == itemCount - 1) {
          // Built only when the list scrolls this far: ask for the next page.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) ref.read(postProvider.notifier).loadMore();
          });
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (rawIndex == stripIndex) return const FollowSuggestionsStrip();
        final index = rawIndex > stripIndex ? rawIndex - 1 : rawIndex;
        final groupSize = adCount == 0 ? 1 << 30 : adInterval + 1;
        final isAdSlot =
            (index + 1) % groupSize == 0 && (index + 1) ~/ groupSize <= adCount;
        if (isAdSlot) {
          return NativeAdCard(key: ValueKey('ad_${index ~/ groupSize}'));
        }

        final postIndex = index - (index ~/ groupSize);
        final post = posts[postIndex];
        return PostCard(
          key: ValueKey(post.id),
          myHeight: height,
          myWidth: width,
          post: post,
        );
      },
    );
  }

  Widget _buildErrorMessage(String errorMessage) {
    return ErrorStateWidget(
      message: errorMessage,
      onRetry: () => ref.read(postProvider.notifier).fetchPosts(),
    );
  }

  Widget _buildNoPostsMessage() {
    return EmptyStateWidget(
      icon: Icons.dynamic_feed_outlined,
      title: AppLocalizations.of(context)!.noPostsYet,
      subtitle: AppLocalizations.of(context)!.tryFollowing,
    );
  }

  @override
  bool get wantKeepAlive => true;
}
