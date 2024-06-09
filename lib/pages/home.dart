import 'package:flutter/material.dart';
import 'feed.dart';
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
      body: SafeArea(
        child: _children[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: onTabTapped,
        iconSize: 25,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon:
                Icon(Icons.home_filled, color: Theme.of(context).primaryColor),
                label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined,
                color: Theme.of(context).primaryColor),
          label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, color: Theme.of(context).primaryColor),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_2_rounded,
                color: Theme.of(context).primaryColor),
            label: '',
          ),
        ],
      ),
    );
  }
}
