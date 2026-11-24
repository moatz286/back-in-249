import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_provider.dart';
import 'home.dart';
import '../widgets/auth/auth_form.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
        final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: themeState.isDarkMode ? theme.appBarTheme.backgroundColor : theme.cardColor,
      body: SafeArea(
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              User? user = snapshot.data;

              if (user == null) {
                return Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height,
                  color: theme.secondaryHeaderColor, // Use themed background color
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (Rect bounds) {
                              return const LinearGradient(
                                colors: [
                                  Colors.red,
                                  Colors.black,
                                  Colors.green,
                                ],
                              ).createShader(bounds);
                            },
                            child: Text(
                              '249',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).textTheme.displayLarge?.color, // Use themed text color
                              ),
                            ),
                          ),
                          const AuthForm(),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const Home();
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}