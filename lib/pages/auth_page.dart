import 'package:flutter/material.dart';
import '../widgets/auth_form.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // final FirebaseAuth _auth = FirebaseAuth.instance;

  // // Check current user and navigate to feed page if logged in
  // void checkCurrentUser() {
  //   if (_auth.currentUser != null) {
  //     // User is already logged in, navigate to feed page
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(builder: (context) => const Feed()),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height,
          decoration: const BoxDecoration(
            // image: DecorationImage(
            //   image: AssetImage('assets/bg-1.png'),
            //   fit: BoxFit.fitHeight
            // ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [Colors.red, Colors.black, Colors.green],
                      ).createShader(bounds);
                    },
                    child: const Text(
                      '249',
                      style:
                          TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
                    ),
                  ),
                  // const Spacer(),
                  const AuthForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
