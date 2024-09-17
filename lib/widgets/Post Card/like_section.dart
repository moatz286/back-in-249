import 'package:flutter/material.dart';

import '../../helpers/user_provider.dart';
import '../like_animtion.dart';

Row likeSection(UserProvider userProvider, BuildContext context, List<String> likes, Function emojiPicker) {
    return Row(
          children: [
            //like
            LikeAnimation(
              isAnimating:
                  likes.contains(userProvider.userModel?.id),
              smallLike: true,
              child: IconButton(
                  onPressed: () async {
                    // await FireStoreMethods().likePost(widget.snap['postId'],
                    //    user.uid, widget.snap['likes']);
                    // setState(() {
                    //   isAnimating = true;
                    // });
                    emojiPicker(context);
                  },
                  icon: likes
                          .contains(userProvider.userModel?.id)
                      ? const Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 32,
                        )
                      : const Icon(
                          Icons.favorite_border_sharp,
                          size: 32,
                        )),
            ),
          ],
        );
  }