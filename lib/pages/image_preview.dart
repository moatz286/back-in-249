import 'package:back_in_249/widgets/Post%20Card/card_header.dart';
import 'package:back_in_249/widgets/Post%20Card/card_image.dart';
import 'package:back_in_249/widgets/Post%20Card/details_section.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class ImagePreview extends StatelessWidget {
 final String postUid;
 final String caption;
 final String location;
 final List<String> images;
 final DateTime date;
 final List<String> likes;

  
  const ImagePreview({super.key, required this.postUid, required this.caption, required this.location, required this.images, required this.likes, required this.date, });

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(title: const Text("Post"),
      centerTitle: true,),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: SingleChildScrollView(child: Column(
            children: [
              cardHeader(FirebaseFirestore.instance, postUid),
              cardImage(context, width, height, images),
              detailsSection(context, likes, date, 'name', caption)
            ],
          ))
        ),
      ),
    );
  }
}
