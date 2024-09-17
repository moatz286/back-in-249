import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zoom_pinch_overlay/zoom_pinch_overlay.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../helpers/emoji_provider.dart';
import '../../helpers/post_provider.dart';
import '../../helpers/user_provider.dart';
import '../../models/post.dart';
import '../like_animtion.dart';
import 'post_card.dart';
import 'card_header.dart';
import 'card_image.dart';
import 'reaction_section.dart';
import 'details_section.dart';

class CardContainer extends StatefulWidget {
  final BuildContext context;
  final PostModel post;
  final UserProvider userProvider;
  final FirebaseFirestore firestore;
  final double width;
  final double height;
  final String name;
  const CardContainer({
    super.key,
    required this.context,
    required this.post,
    required this.userProvider,
    required this.firestore,
    required this.width,
    required this.height,
    required this.name,
  });

  @override
  State<CardContainer> createState() => _CardContainerState();
}

class _CardContainerState extends State<CardContainer> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);
    final emojisProvider = Provider.of<EmojisProvider>(context);
    
//     // Fetch post reactions on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      emojisProvider.fetchPostReactions(widget.post.id);
    });

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 1),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: cardHeader(widget.firestore, widget.post.userId),
          ),
          GestureDetector(
            onDoubleTap: () async {
              postProvider.toggleReaction(
                  widget.post.id, FirebaseAuth.instance.currentUser!.uid, '❤️');
            },
            child: ZoomOverlay(
              modalBarrierColor: Colors.black12, // optional
              minScale: 0.5, // optional
              maxScale: 3.0, // optional
              twoTouchOnly: true,
              animationDuration: const Duration(milliseconds: 300),
              animationCurve: Curves.fastOutSlowIn,
              child: PageStorage(
                bucket: PageStorageBucket(),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    cardImage(context, widget.width, widget.height,
                        widget.post.image),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isAnimating ? 1 : 0,
                      child: LikeAnimation(
                        isAnimating: isAnimating,
                        duration: const Duration(
                          milliseconds: 400,
                        ),
                        onEnd: () {
                          setState(() {
                            isAnimating = false;
                          });
                        },
                        child: const Icon(
                          Icons.favorite,
                          color: Color.fromRGBO(255, 255, 255, 1),
                          size: 130,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),

          //like comment save section
          reactionSection(
            context,
            emojisProvider,
            widget.post.id,
            widget.post.userId,
          ),
          //number of likes , description and number of comments
          detailsSection(
            context,
            widget.post.emojis,
            widget.post.timestamp,
            widget.name,
            widget.post.caption,
          ),
        ],
      ),
    );
  }
}
