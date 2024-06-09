import 'package:back_in_249/helpers/auth_user.dart';
import 'package:back_in_249/models/user.dart';
import 'package:back_in_249/widgets/loading_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../pages/feed.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({super.key});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  // Implementation of input field functions and form validation

  // Toggle visibility function

  // Authenticate user function
  //  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSignUpMode = false;
  String _errorMessage = '';

  late bool _loading = false;

  void toggleVisibility() {
    setState(() {
      _isSignUpMode = !_isSignUpMode;
    });
  }
  _inProsses() {
    if (_loading) {
      if(!mounted)  return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Feed()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  // Authenticate user function
  Future<void> authenticateUser(BuildContext context) async {
    setState(() {
      _loading = true;
    });
    try {
      UserModel user = UserModel(
          id: const Uuid().v4(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim());
      if (_isSignUpMode) {
        user.signUp();
      } else {
        setState(() {
          _loading = true;
        });
        user = await AuthUser().signInUser(
            _emailController.text.trim(), _passwordController.text.trim());
      }
      if (!context.mounted) return;

      setState(() {
        _loading = false;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Feed()),
      );

      // Handle successful authentication (e.g., navigate to the feed page)
    } on FirebaseAuthException catch (e) {
      showErrorMessage(context, getErrorMessage(e.code));
    } catch (error) {
      showErrorMessage(
          context, '$_errorMessage, An error occurred. Please try again.');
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
      // Add more cases for other error codes as needed
      default:
        return 'An error occurred. Please try again.';
    }
  }

  void showErrorMessage(BuildContext context, String message) {
    setState(() {
      _errorMessage = message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // void authenticateUser() async {
  //   if (_formKey.currentState!.validate()) {
  //     if (_isSignUpMode) {
  //       try {
  //         UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
  //           email: _emailController.text,
  //           password: _passwordController.text,
  //         );
  //         // Handle successful sign up
  //       } catch (e) {
  //         // Handle sign up error
  //         print(e);
  //       }
  //     } else {
  //       try {
  //         UserCredential userCredential = await _auth.signInWithEmailAndPassword(
  //           email: _emailController.text,
  //           password: _passwordController.text,
  //         );
  //         // Handle successful login
  //       } catch (e) {
  //         // Handle login error
  //         print(e);
  //       }
  //     }
  //   }
  // }
  Widget buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      validator: (value) {
        if (value!.isEmpty) {
          return 'Please enter your email';
        }
        return null;
      },
    );
  }

  Widget buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      validator: (value) {
        if (value!.isEmpty) {
          return 'Please enter your password';
        }
        return null;
      },
    );
  }

  Widget buildConfirmPasswordField() {
    return _isSignUpMode
        ? TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: const Icon(Icons.lock),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
            ),
            validator: (value) {
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          )
        : const SizedBox();
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? _inProsses()
        : Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildEmailField(),
                const SizedBox(height: 10),
                buildPasswordField(),
                const SizedBox(height: 10),
                buildConfirmPasswordField(),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _emailController.text == '' &&
                          _passwordController.text == ''
                      ? null
                      : authenticateUser(context),
                  child: _isSignUpMode
                      ? const Text('Sign Up')
                      : const Text('Sign In'),
                ),
                TextButton(
                  onPressed: toggleVisibility,
                  child: _isSignUpMode
                      ? const Text('Already have an account? Sign In')
                      : const Text('Create an account'),
                ),
              ],
            ),
          );
  }

}
