import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/widgets/post_card.dart';
import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';

class PostPage extends ConsumerStatefulWidget {
  final PostModel post;

  const PostPage({super.key, required this.post});

  @override
  ConsumerState<PostPage> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostPage> {
  final ScrollController _scrollController = ScrollController();
  double scrollPosition = 0; // To store the scroll position

  @override
  void initState() {
    super.initState();
    // Listen to the scroll events to update the scroll position
    _scrollController.addListener(() {
      scrollPosition = _scrollController.position.pixels;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    var size2 = MediaQuery.of(context).size;
    return Scaffold(
        backgroundColor: SudanWallpaper.backgroundOf(context),
        appBar: AppBar(title: Text(localizations!.post)),
        body: SudanWallpaper(
            child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                shrinkWrap: true,
                children: <Widget>[
                  PostCard(
                    post: widget.post,
                    myHeight:
                        isLandscape ? size2.height * 0.6 : size2.height * 0.6,
                    myWidth: isLandscape ? size2.height : size2.width,
                  ),
                ],
              ),
            ),
          ],
        )));
  }
}
