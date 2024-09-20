import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../helpers/user_provider.dart';
import '../utils/colors.dart';
import 'likes.dart';
import 'feed.dart';
import 'post.dart';
import 'profile.dart';
import 'search_page.dart';

class Home extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback? toggleTheme;

  const Home({
    super.key,
     this.isDarkMode = false,
     this.toggleTheme,
  });

  @override
  State<Home> createState() => _HomeSceenState();
}

class _HomeSceenState extends State<Home> {
  final user = FirebaseAuth.instance.currentUser!;
  int _page = 0;
  late PageController pageController;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    addData();
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
  }

  addData() async {
    UserProvider userProvider = Provider.of(context, listen: false);
    await userProvider.fetchUserDetails(user.uid);
  }

  void onPageChanged(int page) {
    setState(() {
      _page = page;
    });
  }

  void navigationPageSelected(int page) {
    pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    var uid2 = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      drawer: ListView(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundColor: Colors.amber,
          ),
          Switch(
            value: widget.isDarkMode,
            onChanged: (value) {
              // Call the toggle function when the switch changes
              widget.toggleTheme!();
            },
          ),
        ],
      ),
      body: PageStorage(
        bucket: PageStorageBucket(),
        child: PageView(
          controller: pageController,
          onPageChanged: onPageChanged,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            Feed(
              currentUserId: uid2,
            ),
            const SearchPage(),
            const PostPage(),
            LikesPage(
              userId: uid2,
            ),
            ProfilePage(
              userId: uid2,
            ),
          ],
        ),
      ),
      bottomNavigationBar: CupertinoTabBar(
        backgroundColor: mobileBackgroundColor,
        items: [
          BottomNavigationBarItem(
            icon: _page == 0
                ?  Icon(
                    Icons.home,
                    color: Theme.of(context).primaryColor,
                  )
                :  Icon(
                    Icons.house,
                    color: Theme.of(context).cardColor,
                    // color: secondaryColor,
                  ),
            label: '',
            // backgroundColor: primaryColor,
          ),
          BottomNavigationBarItem(
            icon: _page == 1
                ?  Icon(
                    Icons.search,
                    color: Theme.of(context).primaryColor
                    // color: blackColor,
                  )
                : Icon(
                    Icons.search,
                    color: Theme.of(context).cardColor,
                    // color: secondaryColor,
                  ),
            label: '',
            // backgroundColor: primaryColor,
          ),
          BottomNavigationBarItem(
            icon: _page == 2
                ?  Icon(
                    Icons.add_circle,
                    color: Theme.of(context).primaryColor
                    // color: blackColor,
                  )
                :  Icon(
                    Icons.add_circle,
                   color:  Theme.of(context).cardColor
                    // color: secondaryColor,
                  ),
            label: '',
            // backgroundColor: primaryColor,
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.favorite,
              color: _page == 3 ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
            ),
            label: '',
            // backgroundColor: primaryColor,
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.person,
              color: _page == 4 ?  Theme.of(context).primaryColor :  Theme.of(context).cardColor,
            ),
            label: '',
            // backgroundColor: Theme.of(context).primaryColor,
          )
        ],
        onTap: navigationPageSelected,
      ),
    );
  }
}
