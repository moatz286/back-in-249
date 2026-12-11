import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/feed/widgets/post_card.dart';
import 'package:back_in_249/features/feed/widgets/native_ad_card.dart';
import 'package:back_in_249/features/feed/widgets/feed_wallpaper.dart';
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

  /// Feed scroll position, which drives the wallpaper's parallax drift.
  final ValueNotifier<double> _scrollOffset = ValueNotifier(0);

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
    final themeState = ref.watch(themeProvider);

    final isDark = themeState.isDarkMode;

    return Scaffold(
      backgroundColor:
          isDark ? FeedWallpaper.darkBackground : FeedWallpaper.lightBackground,
      body: FeedWallpaper(
        isDark: isDark,
        scrollOffset: _scrollOffset,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.depth == 0 &&
                notification.metrics.axis == Axis.vertical) {
              _scrollOffset.value = notification.metrics.pixels;
            }
            return false;
          },
          child: RefreshIndicator.adaptive(
            onRefresh: () async {
              if (mounted) {
                await ref.read(postProvider.notifier).fetchPosts();
              }
            },
            child: SafeArea(
              child: postState.isLoading && postState.postsFromFollowers.isEmpty
                  ? _buildLoadingIndicator()
                  : _buildPostList(postState),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollOffset.dispose();
    super.dispose();
  }

  Widget _buildLoadingIndicator() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (_, __) => const ShimmerPostCard(),
    );
  }

  Widget _buildPostList(PostState postState) {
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
    const adInterval = 8;
    final postCount = postState.postsFromFollowers.length;
    final adCount = postCount ~/ adInterval;
    final itemCount = postCount + adCount;

    return ListView.builder(
      itemCount: itemCount,
      controller: _scrollController,
      itemBuilder: (context, index) {
        final groupSize = adInterval + 1;
        final isAdSlot =
            (index + 1) % groupSize == 0 && (index + 1) ~/ groupSize <= adCount;
        if (isAdSlot) {
          return NativeAdCard(key: ValueKey('ad_${index ~/ groupSize}'));
        }

        final postIndex = index - (index ~/ groupSize);
        final post = postState.postsFromFollowers[postIndex];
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
