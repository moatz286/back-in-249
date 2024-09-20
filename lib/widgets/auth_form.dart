import 'package:back_in_249/widgets/Post%20Card/post_card.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import 'package:connectivity/connectivity.dart';
import 'package:provider/provider.dart';

import '../helpers/user_provider.dart';
import '../pages/home.dart';
import 'loading.dart';
import 'name_field.dart';
import 'confirm_password_field.dart';
import 'email_field.dart';
import 'password_field.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({super.key});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  // Implementation of input field functions and form validation
  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
  String _errorMessage = '';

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
    setState(() {
      _isSignUpMode = !_isSignUpMode;
    });
  }

  // Authenticate user function
  Future<void> authenticateUser(BuildContext context) async {
       final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() {
      _loading = true;
    });
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      if (context.mounted) {
        showErrorMessage(context, 'No Internet Connection');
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
          setState(() {
            _loading = true;
          });
          if (context.mounted) {
            await userProvider.signUp(
                _emailController.text.trim(),
                _passwordController.text.trim(),
                _nameController.text.trim(),
                getRandomString(15));
            _emailController.text;
            _passwordController.text;
          }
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
          else if (context.mounted && UserProvider().userModel != null) {
            _emailController.clear();
            _nameController.clear();
            _passwordController.clear();
            _confirmPasswordController.clear();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const Home(),
              ),
            );
          }
        
        }

        // Handle successful authentication (e.g., navigate to the feed page)
      } on FirebaseAuthException catch (e) {
        if (context.mounted) {
          showErrorMessage(
            context,
            getErrorMessage(
              '$e: ${e.code}',
            ),
          );
        }
      } catch (error) {
        if (context.mounted) {
          showErrorMessage(
            context,
            '$error. $_errorMessage, An error occurred. Please try again.',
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

  String getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'invalid-email':
        return 'The email address is invalid.';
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
    if (mounted) {
      setState(() {
        _errorMessage = message;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  void showLoadingPage() {
    showDialog(
      context: context,
      builder: (builder) => const Center(
        child: LoadingIndicator(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final TextStyle kMyTextStyle = TextStyle(color: Theme.of(context).primaryColor,fontSize: 16,fontWeight: FontWeight.w600);
    return Stack(
      children: [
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
                theme: Theme.of(context),
              ),
              const SizedBox(height: 10),
              EmailField(
                emailController: _emailController,
                inputFieldFocusNode2: _inputFieldFocusNode2,
                theme: Theme.of(context),
              ),
              const SizedBox(height: 10),
              PasswordField(
                inputFieldFocusNode3: _inputFieldFocusNode3,
                passwordController: _passwordController,
                theme: Theme.of(context),

              ),
              const SizedBox(height: 10),
              ConfirmPasswordField(
                inputFieldFocusNode4: _inputFieldFocusNode4,
                isSignUpMode: _isSignUpMode,
                confirmPasswordController: _confirmPasswordController,
                passwordController: _passwordController,
                theme: Theme.of(context),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                // style: ButtonStyle(backgroundColor: Theme.of(context)..),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // If the form is valid, proceed with the authentication logic
                    authenticateUser(context);
                  } else {
                    showErrorMessage(context,
                        'Please fix the errors in red before submitting.');
                  }
                },
                child: _isSignUpMode
                    ? _loading
                        ? const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          )
                        : Text('انشاء',style: kMyTextStyle)
                    : _loading
                        ? const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          )
                        :  Text('دخول',style: kMyTextStyle,),
              ),
              TextButton(
                onPressed: toggleVisibility,
                // style: Theme.of(context).s,
                child: _isSignUpMode
                    ?  Text('هل تملك حساب بالفعل؟ تسجيل الدخول',style: kMyTextStyle,)
                    :  Text('انشاء حساب',style: kMyTextStyle,),
              ),
              ElevatedButton.icon(
              onPressed: () async {
                // User? user = await _;
                // if (user != null) {
                //   print("User signed in: ${user.displayName}");
                // }
                setState(() {
                  isAnimating = true;
                });
                await userProvider.signInWithGoogle(getRandomString(15));
                // authenticateUser(context);
                              setState(() {
                  isAnimating = false;
                });
              },
              icon: const Icon(Icons.g_mobiledata_outlined), // Icon for the button
              label: const Text("Sign In with Google"), // Text for the button
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white, backgroundColor: Colors.redAccent, // Text color
                // Add other styles as necessary
              ),
            ),
            ],
          ),
        ),
      ],
    );
  }
}
