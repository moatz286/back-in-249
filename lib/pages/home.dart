import 'package:back_in_249/pages/feed.dart';
import 'package:flutter/material.dart';

import './post.dart';
import 'profile.dart';
import 'search_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  final List<Widget> _children = [
    const Feed(),
    const PostPage(),
    const SearchPage(),
    const ProfilePage()

  ];

  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: onTabTapped,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, color: Theme.of(context).primaryColor),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, color: Theme.of(context).primaryColor),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person, color: Theme.of(context).primaryColor),
            label: 'Profile',
          ),
        ],
      ),);
  }
}