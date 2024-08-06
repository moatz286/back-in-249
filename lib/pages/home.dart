import 'package:firebase_auth/firebase_auth.dart';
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
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int _currentIndex = 0;
  User? currentUser;
  @override
  void initState() {
    super.initState();
    currentUser = _auth.currentUser;
  }

  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [
       Feed(currentUserId: currentUser!.uid,),
      const PostPage(),
      const SearchPage(),
      ProfilePage(
        userId: currentUser!.uid,
      )
    ];
    return Scaffold(
      body: SafeArea(
        child: children[_currentIndex],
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
