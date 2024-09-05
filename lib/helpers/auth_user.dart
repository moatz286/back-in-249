import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthUser {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late UserCredential userCredential;
  

//get snapshot of current user data
  // Future<UserModel> getUserDetails() async {
  //   User currentUser = _auth.currentUser!;
  //   DocumentSnapshot snap =
  //       await _firestore.collection('users').doc(currentUser.uid).get();

  //   return UserModel.fromFirestore(snap.data() as Map<String, dynamic>);
  // }
  Future<void> signUpUser({ required String name,
    required String email,
    required String password,
    required String handler,
   }) async {
    // Implementation for user sign up
    try {
      await _auth
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
          await FirebaseFirestore.instance
              .collection('users')
              .doc()
              .set({
            'id': userCredential.user?.uid,
            'name': name.toLowerCase(),
            'handler': handler,
            'profilePicUrl': 'profilePicUrl',
            'email': email,
            'posts': [],
            'followers': [],
            'following': [],
          });
      // User? user = userCredential.user;    
      
    } catch (e) {
      return;
      
    }
    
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
