import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/utils/theme.dart';
import 'helpers/post_provider.dart';
import 'helpers/user_provider.dart';
import 'helpers/emoji_provider.dart';
import 'pages/auth_page.dart';
import 'pages/home.dart';
import 'pages/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(MobileAds.instance.initialize());
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    // appleProvider: AppleProvider.deviceCheck
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This boolean variable holds the theme mode - true for dark mode, false for light mode.
  bool _isDarkMode = false;

  // This function toggles the theme mode.
  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PostProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => EmojisProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Back in 249',
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            // Check if connection state is active
            if (snapshot.connectionState == ConnectionState.active) {
              User? user = snapshot.data;

              if (user == null) {
                // User is not authenticated
                return FutureBuilder<bool>(
                  future: _hasSeenWelcomePage(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Scaffold(
                      appBar: AppBar(),
                      body: SafeArea(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                          ),
                          // child: PostCard(feedPost: PostProvider().posts[0], myHeight: MediaQuery.of(context).size.height, myWidth: MediaQuery.of(context).size.width),
                        ),
                      ),
                    );
                    } else if (snapshot.data == true) {
                      return const AuthPage();
                    }
                    return const WelcomeScreen();
                  },
                );
              }
              // User is authenticated
              return FutureBuilder<bool>(
                future: _hasSeenWelcomePage(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Scaffold(
                      appBar: AppBar(),
                      body: SafeArea(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                          ),
                          // child: PostCard(feedPost: PostProvider().posts[0], myHeight: MediaQuery.of(context).size.height, myWidth: MediaQuery.of(context).size.width),
                        ),
                      ),
                    );
                  } else {
                    return Home(
                      isDarkMode: _isDarkMode, // Pass the current theme mode
                      toggleTheme: _toggleTheme,
                    ); // Pass the function to toggle the theme); // Redirect to Home if authenticated
                  }
                },
              );
            }

            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<bool> _hasSeenWelcomePage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seenWelcomePage') ?? false;
  }
}
