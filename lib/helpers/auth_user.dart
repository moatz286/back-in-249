import 'package:firebase_auth/firebase_auth.dart';

class AuthUser {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future signUpUser(String email, String password) async {
    // Implementation for user sign up
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    
  }

  Future signInUser(String email, String password) async {
    // Implementation for user sign in
    UserCredential userCredential = await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
  }

  // Other user-related functions
}
