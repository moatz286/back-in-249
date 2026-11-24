import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/Post Card/post_card.dart';
import '../widgets/shimmer_box.dart';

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
      if(mounted) {

      ref.read(postProvider.notifier).fetchPosts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final postState = ref.watch(postProvider);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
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
    );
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
      return _buildNoPostsMessage();
    }

    return ListView.builder(
      itemCount: postState.postsFromFollowers.length,
      controller: _scrollController,
      itemBuilder: (context, index) {
        final post = postState.postsFromFollowers[index];
        return PostCard(
          key: ValueKey(post.id),
          myHeight: height,
          myWidth: width,
          post: post,
        );
      },
    );
  }

  Widget _buildNoPostsMessage() {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context)!.noPostsYet,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: themeState.isDarkMode ? Colors.white : theme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.tryFollowing,
            style: TextStyle(
              fontSize: 16,
              color: theme.textTheme.bodyLarge?.color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
