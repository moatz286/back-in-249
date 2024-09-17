import 'dart:async';

import 'package:back_in_249/helpers/post_provider.dart';
import 'package:back_in_249/helpers/user_provider.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'pages/auth_page.dart';
import 'pages/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(MobileAds.instance.initialize());
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    // webProvider: ReCaptchaV3Provider('siteKey'),
    androidProvider: AndroidProvider.playIntegrity,
    // appleProvider: AppleProvider.deviceCheck
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider(),
        ),
        ChangeNotifierProvider(create: (_) => PostProvider(),),
      ],
      child: MaterialApp(
        title: 'Back in 249',
        theme: ThemeData(
          primarySwatch: Colors.teal,
        ),
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              User? user = snapshot.data;
      
              if (user == null) {
                return const AuthPage();
              }
      
              return const Home();
            }
      
            return const Scaffold(
              body: SafeArea(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          },
        ),
        debugShowCheckedModeBanner: false,
  //       routes: {
  //   '/search': (context) => const SearchPage(),
  //   '/profile': (context) => ProfilePage(user:  ModalRoute.of(context) as UserModel,),
  // },

      ),
    );
  }
}
