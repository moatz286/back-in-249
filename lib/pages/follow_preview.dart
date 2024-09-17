import 'package:flutter/material.dart';

class FollowPreview extends StatelessWidget {
  final String title;
  final List<dynamic> followers;
  const FollowPreview({super.key, required this.title, required this.followers});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: ListView.builder(
      itemCount: followers.length,
      itemBuilder: (BuildContext context, int index) { 
      return   ListTile(title: Text(followers[index]),);
     }, ),);
  }
}