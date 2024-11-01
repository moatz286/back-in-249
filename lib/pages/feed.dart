import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:back_in_249/widgets/loading.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/Post Card/post_card.dart';

class Feed extends StatefulWidget {
  final String currentUserId;

  const Feed({super.key, required this.currentUserId});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localizations = AppLocalizations.of(context);
    final postProvider = Provider.of<PostProvider>(context);
     final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    bool isLoading = postProvider.isLoading;
    bool isEmpty = postProvider.postsFromFollowers.isEmpty;
    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        title: Text(localizations!.feed),
        centerTitle: true,
      ),
      body: isLoading && isEmpty
          ? _buildLoadingIndicator()
          : _buildPostList(postProvider),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(child: LoadingIndicator());
  }

  Widget _buildPostList(PostProvider postProvider) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    if (postProvider.postsFromFollowers.isEmpty) {
      return _buildNoPostsMessage(); // Added this line
    }

    return Stack(
      children: [
        ListView.builder(
          itemCount: postProvider.postsFromFollowers.length,
          controller: _scrollController,
          itemBuilder: (context, index) {
            final post = postProvider.postsFromFollowers[index];
            return PostCard(
              key: ValueKey(post.id),
              myHeight: height,
              myWidth: width,
              post: post,
            );
          },
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: MyBannerAdWidget(
              adSize: AdSize(width: width.toInt(), height: 50)),
        ),
        // postProvider.isLoading && postProvider.postsFromFollowers.isNotEmpty
        //     ? _buildLoadingIndicator()
        //     : const SizedBox()
      ],
    );
  }

  Widget _buildNoPostsMessage() {
 final themeProvider = Provider.of<ThemeProvider>(context);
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
              color: themeProvider.isDarkMode ? Colors.white : theme.primaryColor, // Use theme's primary color
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.tryFollowing,
            style: TextStyle(
              fontSize: 16,
              color: theme
                  .textTheme.bodyLarge?.color, // Use theme's body text color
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
