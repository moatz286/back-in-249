import 'package:back_in_249/pages/about_app.dart';
import 'package:back_in_249/pages/privacy_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:connectivity/connectivity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../providers/emoji_provider.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import 'notifications.dart';
import 'feed.dart';
import 'add_post.dart';
import 'profile.dart';
import 'search_page.dart';
import 'settings.dart';
import 'terms_of_service.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
  });

  @override
  State<Home> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<Home> {
  final Connectivity _connectivity = Connectivity();
  late Stream<ConnectivityResult> _connectivityStream;
  final user = FirebaseAuth.instance.currentUser!;
  int _page = 0;
  final int _notificationCount = 0; // Count of new notifications
  late PageController pageController;
  late String name = '';
  late String email = '';
  late String picture = '';

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    addData(); // Call the function to fetch user details
    _connectivityStream = _connectivity.onConnectivityChanged;
    _connectivityStream.listen((connectivityResult) {
      if (connectivityResult != ConnectivityResult.none) {
        // Call the method to sync local reactions with Firestore
        if (!mounted) return;
        Provider.of<EmojisProvider>(context, listen: false)
            .syncLocalReactionsWithFirestore();
        Provider.of<PostProvider>(context, listen: false).syncWithFirebase();
      }
    });
  }

  Future<void> addData() async {
    // Access the UserProvider instance
    UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);

    // Fetch user details, awaiting completion
    await userProvider.fetchUserDetails(user.uid);

    // After data is fetched, access the userModel safely
    final userModel = userProvider.userModel;

    // Update the states accordingly
    if (!mounted) return;
    setState(() {
      name = userModel?.name ?? ''; // Handle potential nulls
      email = userModel?.email ?? '';
      picture = userModel?.profilePicUrl ?? '';
    });
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
  }

  void onPageChanged(int page) {
    if (!mounted) return;
    setState(() {
      _page = page;
    });
  }

  void navigationPageSelected(int page) {
    pageController.jumpToPage(page);
  }

  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    var uid2 = FirebaseAuth.instance.currentUser!.uid;
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    final disabledColor = Colors.black12.withOpacity(0.2);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: theme.appBarTheme.backgroundColor,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                name.isNotEmpty ? capitalizeName(name) : 'User Name',
                style: theme.textTheme.bodyLarge!.copyWith(
                    color: theme.canvasColor, fontWeight: FontWeight.w600),
              ),
              accountEmail: Text(
                email.isNotEmpty ? email : 'user@example.com',
                style: theme.textTheme.bodyLarge!.copyWith(
                    color: theme.canvasColor, fontWeight: FontWeight.w600),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage(
                  picture.isNotEmpty ? picture : '', // Fallback image
                ),
              ),
              decoration: BoxDecoration(
                color: theme.cardColor,
              ),
            ),
            ListTile(
              leading:
                  Icon(Icons.person, color: theme.textTheme.bodyLarge?.color),
              title: Text(
                localizations!.profile,
                style: theme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ProfilePage(userId: uid2)));
              },
            ),
            ListTile(
              leading:
                  Icon(Icons.settings, color: theme.textTheme.bodyLarge?.color),
              title: Text(
                localizations.settings,
                style: theme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const SettingsPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip,
                  color: theme.textTheme.bodyLarge?.color),
              title: Text(
                localizations.privacyPolicy,
                style: theme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const PrivacyPolicyPage()));
              },
            ),
            ListTile(
                title: Text(
                  "Terms of Service",
                  style: theme.textTheme.bodyLarge,
                ),
                leading: Icon(Icons.description,
                    color: theme.textTheme.bodyLarge?.color),
                onTap: () {
                  // Navigate to Terms of Service Page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TermsOfServicePage(),
                    ),
                  );
                }),
            ListTile(
              title: Text('About App',style: theme.textTheme.bodyLarge,),
              leading: Icon(
                Icons.info_outline_rounded,
                color: theme.textTheme.bodyLarge?.color,
              ),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const AboutAppPage()));
              },
            ),
            ListTile(
              onTap: () async {
                await userProvider.signOut();

                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              leading: const Icon(Icons.exit_to_app_outlined,
                  color: Colors.red), // Color for exit icon
              title: Text(
                localizations.logout,
                style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? Colors.white
                      : theme.textTheme.bodyLarge!.color,
                ), // Red color for logout option
              ),
            ),
            ListTile(
              title: Text(
                localizations.darkMode,
                style: theme.textTheme.bodyLarge,
              ),
              trailing: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.nightlight,
                color: Colors.white,
              ),
              leading: Switch(
                value: themeProvider.isDarkMode,
                inactiveThumbColor: theme.appBarTheme.backgroundColor,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
                activeColor: theme.canvasColor,
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                localizations.appVersion("1.0.0"),
                style: TextStyle(
                    fontSize: 14, color: theme.textTheme.bodyLarge?.color),
              ),
            ),
          ],
        ),
      ),
      body: PageStorage(
        bucket: PageStorageBucket(),
        child: PageView(
          controller: pageController,
          onPageChanged: onPageChanged,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            Feed(currentUserId: uid2),
            const SearchPage(),
            const PostPage(),
            const NotificationsPage(),
            ProfilePage(userId: uid2),
          ],
        ),
      ),
      bottomNavigationBar: CupertinoTabBar(
        backgroundColor: themeProvider.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : theme.scaffoldBackgroundColor,
        items: [
          BottomNavigationBarItem(
            icon: _page == 0
                ? Icon(Icons.home,
                    color: themeProvider.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor)
                : Icon(Icons.home,
                    color: themeProvider.isDarkMode
                        ? disabledColor
                        : theme.cardColor),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: _page == 1
                ? Icon(Icons.search,
                    color: themeProvider.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor)
                : Icon(Icons.search,
                    color: themeProvider.isDarkMode
                        ? disabledColor
                        : theme.cardColor),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: _page == 2
                ? Icon(Icons.add_circle,
                    color: themeProvider.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor)
                : Icon(Icons.add_circle,
                    color: themeProvider.isDarkMode
                        ? disabledColor
                        : theme.cardColor),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                _page == 3
                    ? Icon(
                        Icons.notifications,
                        color: themeProvider.isDarkMode
                            ? theme.canvasColor
                            : theme.primaryColor,
                      )
                    : Icon(
                        Icons.notifications,
                        color: themeProvider.isDarkMode
                            ? disabledColor
                            : theme.cardColor,
                      ),
                if (_notificationCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 10,
                        minHeight: 10,
                      ),
                      child: Text(
                        '$_notificationCount',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 8),
                      ),
                    ),
                  ),
              ],
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: _page == 4
                ? Icon(
                    Icons.person,
                    color: themeProvider.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor,
                  )
                : Icon(
                    Icons.person,
                    color: themeProvider.isDarkMode
                        ? disabledColor
                        : theme.cardColor,
                  ),
            label: '',
          ),
        ],
        onTap: navigationPageSelected,
      ),
    );
  }
}
