import 'package:back_in_249/pages/post_page.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class UserPostsGrid extends StatefulWidget {
  final dynamic userPosts;
  final double height;
  final String? userId;
  const UserPostsGrid(
      {super.key, required this.height, this.userPosts, required this.userId});

  @override
  State<UserPostsGrid> createState() => _UserPostsGridState();
}

class _UserPostsGridState extends State<UserPostsGrid> {
  
  @override
  Widget build(BuildContext context) {
    List posts = widget.userPosts;
    
    return  SizedBox(
      // color: ,
      height: widget.height / 2,
      child:  GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.userPosts.length,
        itemBuilder: (context, index) {
          final post = posts.reversed.toList();
          final postData = post[index];
          final id = postData['id'];

          return InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    PostScreen(userId: widget.userId as String, postId: id),
              ),
            ),
            child: SizedBox(
              height: widget.height / 2,
              width: MediaQuery.of(context).size.width / 3,
              child: CachedNetworkImage(
                imageUrl: postData["image"][0],
                placeholder: (context, url) => Container(
                  color: Theme.of(context).primaryColor,
                ),
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          );
        },
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
            childAspectRatio: 1.2),
      ),
    );
  }
}
