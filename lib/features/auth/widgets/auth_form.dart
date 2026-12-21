import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/widgets/google_g_icon.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/auth/widgets/name_field.dart';
import 'package:back_in_249/features/auth/widgets/confirm_password_field.dart';
import 'package:back_in_249/features/auth/widgets/email_field.dart';
import 'package:back_in_249/features/auth/widgets/password_field.dart';

class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({super.key});

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  // Implementation of input field functions and form validation
  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _inputFieldFocusNode1.dispose();
    _inputFieldFocusNode2.dispose();
    _inputFieldFocusNode3.dispose();
    _inputFieldFocusNode4.dispose();
    super.dispose();
  }

  // Authenticate user function
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _inputFieldFocusNode1 = FocusNode();
  final _inputFieldFocusNode2 = FocusNode();
  final _inputFieldFocusNode3 = FocusNode();
  final _inputFieldFocusNode4 = FocusNode();
  final _formKey = GlobalKey<FormState>();
  final _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  final Random _rnd = Random();
  bool _isSignUpMode = false;

  late bool _loading = false;

  String getRandomString(int length) => String.fromCharCodes(
        Iterable.generate(
          length,
          (_) => _chars.codeUnitAt(
            _rnd.nextInt(_chars.length),
          ),
        ),
      );

  // Toggle visibility function
  void toggleVisibility() {
    if (!mounted) return;
    setState(() {
      _isSignUpMode = !_isSignUpMode;
    });
  }

  // Authenticate user function
  Future<void> authenticateUser(BuildContext context, UserNotifier userProvider, UserState userState) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
    });
    final result = ref.read(internetConnectionProvider);
    if (!result) {
      if (context.mounted) {
        showErrorMessage(context, AppLocalizations.of(context)!.noInternetSignIn);
        if (!mounted) return;
        setState(() {
          _loading = false;
        });
      }
    } else {
      _inputFieldFocusNode1.unfocus();
      _inputFieldFocusNode2.unfocus();
      _inputFieldFocusNode3.unfocus();
      _inputFieldFocusNode4.unfocus();
      try {
        if (_isSignUpMode) {
          if (!mounted) return;
          setState(() {
            _loading = true;
          });
          if (context.mounted) {
            await userProvider.signUp(
                _emailController.text.trim(),
                _passwordController.text.trim(),
                _nameController.text.trim(),
                getRandomString(15));
            _emailController.clear();
            _passwordController.clear();
          }
          if (!mounted) return;
          setState(() {
            _loading = false;
          });
        } else {
          if (context.mounted) {
            await userProvider.signIn(
              _emailController.text.trim(),
              _passwordController.text.trim(),
            );
          }
        }

        // Handle successful authentication (e.g., navigate to the feed page)
      } on FirebaseAuthException catch (e) {
        if (context.mounted) {
          showErrorMessage(
            context,
            getErrorMessage(e.code),
          );
        }
      } catch (error) {
        if (context.mounted) {
          showErrorMessage(
            context,
            'An error occurred. Please try again.',
          );
        }
      }
      if (context.mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Forgot Password Functionality
  Future<void> _resetPassword(BuildContext context) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );
      if (context.mounted) {
        showErrorMessage(
          context,
          'Password reset email sent. Please check your inbox.',
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        showErrorMessage(
          context,
          getErrorMessage(e.code),
        );
      }
    } catch (error) {
      if (context.mounted) {
        showErrorMessage(
          context,
          'An error occurred. Please try again.',
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  String getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Try signing in.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-credential':
        return 'Wrong E-mail or password.';
      case 'user-not-found':
        return 'User not found. Please check your credentials.';
      case 'wrong-password':
        return 'Wrong password. Please try again.';
      case 'The given password is invalid.':
        return 'Password should be at least 6 characters';
      case 'The supplied auth credential is incorrect, malformed or has expired':
        return 'Wrong E-mail or password.';
      // Add more cases for other error codes as needed
      default:
        return 'An error occurred. Please try again.';
    }
  }

  void showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProviderNotifier = ref.read(userProvider.notifier);
    final userState = ref.watch(userProvider);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final TextStyle kMyTextStyle = TextStyle(
        color: themeState.isDarkMode ? Colors.white : theme.primaryColor,
        fontSize: 16,
        fontWeight: FontWeight.w600);
    return Column(
      children: [
        Text(
          _isSignUpMode
              ? AppLocalizations.of(context)!.register
              : AppLocalizations.of(context)!.login,
          style: kMyTextStyle,
        ),
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NameField(
                isSignUpMode: _isSignUpMode,
                nameController: _nameController,
                inputFieldFocusNode1: _inputFieldFocusNode1,
                theme: theme,
              ),
              const SizedBox(height: 10),
              EmailField(
                emailController: _emailController,
                inputFieldFocusNode2: _inputFieldFocusNode2,
                theme: theme,
              ),
              const SizedBox(height: 10),
              PasswordField(
                inputFieldFocusNode3: _inputFieldFocusNode3,
                passwordController: _passwordController,
                theme: theme,
              ),
              const SizedBox(height: 10),
              ConfirmPasswordField(
                inputFieldFocusNode4: _inputFieldFocusNode4,
                isSignUpMode: _isSignUpMode,
                confirmPasswordController: _confirmPasswordController,
                passwordController: _passwordController,
                theme: theme,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    authenticateUser(context, userProviderNotifier, userState);
                  } else {
                    showErrorMessage(context,
                        AppLocalizations.of(context)!.error_fix_form);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeState.isDarkMode ? theme.cardColor : Colors.white,
                  // Add other styles as necessary
                ),
                child: _isSignUpMode
                    ? _loading
                        ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CircularProgressIndicator.adaptive(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor),
                            ),
                          )
                        : Text(AppLocalizations.of(context)!.sign_up, style: kMyTextStyle)
                    : _loading
                        ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CircularProgressIndicator.adaptive(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor),
                            ),
                          )
                        : Text(AppLocalizations.of(context)!.sign_in, style: kMyTextStyle),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
              TextButton(
                onPressed: toggleVisibility,
                child: _isSignUpMode
                    ? Text(
                        AppLocalizations.of(context)!.button_already_have_account,
                        style: kMyTextStyle,
                      )
                    : Text(
                        AppLocalizations.of(context)!.button_create_account,
                        style: kMyTextStyle,
                      ),
              ),
              _isSignUpMode == false ?
                  TextButton(
                    onPressed: () {
                      if (_emailController.text.trim().isEmpty) {
                        showErrorMessage(context, 'Please enter your email address.');
                      } else {
                        _resetPassword(context);
                      }
                    },
                    child: Text(
                      // 'Forgot Password?',
                      AppLocalizations.of(context)!.forgotPassword,
                      style: kMyTextStyle.copyWith(fontSize: 12),
                    ),
                  ) : SizedBox.shrink()
                ],
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  if (!mounted) return;
                  setState(() {
                    _loading = true;
                  });
                  await userProviderNotifier.signInWithGoogle(getRandomString(15),ref);
                  if (!mounted) return;
                  setState(() {
                    _loading = false;
                  });
                },
                icon: const GoogleGIcon(size: 20),
                label: Text(AppLocalizations.of(context)!.button_sign_in_with_google),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.redAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}