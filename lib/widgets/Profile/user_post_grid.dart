import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../pages/image_preview.dart';

Widget buildUserPostsGrid(double height, String uid,List<Map<String, dynamic>> userPosts) {
    return SizedBox(
      // color: ,
      height: height / 2,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: userPosts.length,
        itemBuilder: (context, index) {
          var postData = userPosts[index];
          final id = postData['id'];

          return InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ImagePreview(postId: id, id: uid),
              ),
            ),
            child: SizedBox(
              height: height / 2,
              child: CachedNetworkImage(
                imageUrl: postData["image"][0],
                placeholder: (context, url) => Container(
                  color: Theme.of(context).primaryColor,
                ),
                fit: BoxFit.fitHeight,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          );
        },
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 3,
          mainAxisSpacing: 3,
        ),
      ),
    );
  }