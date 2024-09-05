import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/user_provider.dart';
import '../utils/colors.dart';
import 'feed.dart';
import './post.dart';
import 'profile.dart';
import 'search_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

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
    // Provider.of<UserProvider>(context);

    var uid2 = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      // appBar: AppBar(
      //   actions: [
      //     IconButton(
      //       onPressed: signUserOut,
      //       icon: const Icon(Icons.logout),
      //     )
      //   ],
      // ),
      body: PageView(
        controller: pageController,
        onPageChanged: onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Feed(
            currentUserId: uid2,
          ),
          const SearchPage(),
          const PostPage(),
          const Text('Likes'),
          ProfilePage(
            userId: uid2,
          ),
        ],
      ),
      bottomNavigationBar: CupertinoTabBar(
        backgroundColor: mobileBackgroundColor,
        items: [
          BottomNavigationBarItem(
              icon: _page == 0
                  ? const Icon(
                      Icons.house_rounded,
                      color: blackColor,
                    )
                  : const Icon(
                      Icons.house,
                      color: secondaryColor,
                    ),
              label: '',
              backgroundColor: primaryColor),
          BottomNavigationBarItem(
              icon: _page == 1
                  ? const Icon(
                      Icons.search,
                      color: blackColor,
                    )
                  : const Icon(
                      Icons.search,
                      color: secondaryColor,
                    ),
              label: '',
              backgroundColor: primaryColor),
          BottomNavigationBarItem(
              icon: _page == 2
                  ? const Icon(
                      Icons.add_circle,
                      color: blackColor,
                    )
                  : const Icon(
                      Icons.add_circle,
                      color: secondaryColor,
                    ),
              label: '',
              backgroundColor: primaryColor),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.favorite,
                color: _page == 3 ? blackColor : secondaryColor,
              ),
              label: '',
              backgroundColor: primaryColor),
          BottomNavigationBarItem(
              icon: Icon(
                Icons.person,
                color: _page == 4 ? blackColor : secondaryColor,
              ),
              label: '',
              backgroundColor: primaryColor)
        ],
        onTap: navigationPageSelected,
      ),
    );
  }
}

// class Home extends StatefulWidget {
//   const Home({super.key});

//   @override
//   State<Home> createState() => _HomeState();
// }

// class _HomeState extends State<Home> {
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   int _currentIndex = 0;
//   User? currentUser;
//   @override
//   void initState() {
//     super.initState();
//     currentUser = _auth.currentUser;
//   }

//   void onTabTapped(int index) {
//     setState(() {
//       _currentIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     List<Widget> children = [
//        Feed(currentUserId: currentUser!.uid,),
//       const PostPage(),
//       const SearchPage(),
//       ProfilePage(
//         userId: currentUser!.uid,
//       )
//     ];
//     return Scaffold(
//       body: SafeArea(
//         child: children[_currentIndex],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: onTabTapped,
//         iconSize: 25,
//         showSelectedLabels: false,
//         showUnselectedLabels: false,
//         type: BottomNavigationBarType.fixed,
//         items: [
//           BottomNavigationBarItem(
//             icon:
//                 Icon(Icons.home_filled, color: Theme.of(context).primaryColor),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.add_box_outlined,
//                 color: Theme.of(context).primaryColor),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.search, color: Theme.of(context).primaryColor),
//             label: '',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person_2_rounded,
//                 color: Theme.of(context).primaryColor),
//             label: '',
//           ),
//         ],
//       ),
//     );
//   }
// }
