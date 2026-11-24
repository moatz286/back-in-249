import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/navigation/home.dart';
import 'package:back_in_249/features/auth/widgets/auth_form.dart';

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

    final asyncAuth = ref.watch(authStateChangesProvider);

    return Scaffold(
      backgroundColor: themeState.isDarkMode ? theme.appBarTheme.backgroundColor : theme.cardColor,
      body: SafeArea(
        child: asyncAuth.when(
          loading: () => const SizedBox(),
          error: (e, st) => Center(child: Text('$e')),
          data: (user) {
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
          },
        ),
      ),
    );
  }
}