import 'package:firebase_auth/firebase_auth.dart';

class AuthUser {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late UserCredential userCredential;

  Future signUpUser(String email, String password) async {
    // Implementation for user sign up
    userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future signInUser(String email, String password) async {
    // Implementation for user sign in
    userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    // return userCredential.user;
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }
  // Other user-related functions
}
