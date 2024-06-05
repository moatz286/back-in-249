import 'package:back_in_249/pages/feed.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/auth_page.dart';
import 'pages/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
    await FirebaseAppCheck.instance.activate(
    // webRecaptchaSiteKey: 'recaptcha-v3-site-key',
    androidProvider: AndroidProvider.playIntegrity
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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

         return const Scaffold(body: Center(child: CircularProgressIndicator()));

       },

     ),
      debugShowCheckedModeBanner: false,
    );
  }
}

