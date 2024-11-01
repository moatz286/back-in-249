import 'package:back_in_249/providers/post_provider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../helpers/database_helper.dart';
import '../models/user.dart';

class UserProvider with ChangeNotifier {
  UserModel? _userModel;
  UserModel? get userModel => _userModel;

  bool _isBlockedByProfileUser = false;
  bool get isBlockedByProfileUser => _isBlockedByProfileUser;

  bool _hasBlockedProfileUser = false;
  bool get hasBlockedProfileUser => _hasBlockedProfileUser;

  bool _isBlocked = false;
  bool get isBlocked => _isBlocked;

  List<UserModel> _usersResults = [];
  List<UserModel> get usersResults => _usersResults;

  List<Map<String, dynamic>> _userPosts = [];
  List<Map<String, dynamic>> get userPosts => _userPosts;

  List<UserModel> _searchResults = [];
  List<UserModel> get searchResults => _searchResults;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // UserProvider() {
  //   fetchUserDetails(_auth.currentUser!.uid);
  //   fetchUserPosts(_auth.currentUser!.uid);
  // }

  Future<void> checkBlockStatus(
      String currentUserId, String profileUserId) async {
    _hasBlockedProfileUser =
        await isUserBlockedBy(profileUserId, currentUserId);
    _isBlockedByProfileUser =
        await isUserBlockedBy(currentUserId, profileUserId);
    _isBlocked = _isBlockedByProfileUser || _hasBlockedProfileUser;

    notifyListeners();
  }

  Future<void> fetchUserPosts(String id) async {
    QuerySnapshot postsSnapshot = await _firestore
        .collection('posts')
        .where('userId', isEqualTo: id)
        .get();
    _userPosts = postsSnapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'userId': doc['userId'],
        'image': doc['image'],
        'location': doc['location'],
        'caption': doc['caption'],
        'totalReactions': doc['totalReactions'],
        'timestamp': (doc['timestamp'] as Timestamp).toDate(),
      };
    }).toList();
    notifyListeners();
  }

  Future<void> searchUsers(String query) async {
    QuerySnapshot<Map<String, dynamic>> usersSnapshot = await _firestore
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .limit(20)
        .get();

    _searchResults = usersSnapshot.docs.map((doc) {
      return UserModel.fromFirestore(
        doc.data(),
      );
    }).toList();

    notifyListeners();
  }

  Future<bool> isFollowing(String currentUserId, String targetUserId) async {
    DocumentSnapshot userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(targetUserId)
        .get();

    if (userDoc.exists) {
      final user = userDoc.data() as Map<String, dynamic>;
      List<dynamic> followers = user['followers'] ?? [];
      return followers.contains(currentUserId);
    }
    return false;
  }

  Future<void> getUsers(List<String> ids) async {
    ids.map((id) async {
      QuerySnapshot<Map<String, dynamic>> usersSnapshot = await _firestore
          .collection('users')
          .where('id', isEqualTo: id)
          .limit(50)
          .get();

      _usersResults = usersSnapshot.docs.map((doc) {
        return UserModel.fromFirestore(
          doc.data(),
        );
      }).toList();
    });

    notifyListeners();
  }

  Future<void> fetchUserDetails(String uid) async {
    if (uid.isNotEmpty) {
      // First, check if the user is in local SQLite database
      UserModel? localUser = await DatabaseHelper().readUser(uid);

      if (localUser != null) {
        _userModel = localUser;
      } else {
        // If not found, then fetch from Firestore
        DocumentSnapshot<Map<String, dynamic>> userDoc =
            await _firestore.collection('users').doc(uid).get();

        if (userDoc.exists) {
          // Create UserModel from Firestore data
          _userModel = UserModel.fromFirestore(userDoc.data()!);
          // Save the fetched user in the local database
          await DatabaseHelper().createUser(_userModel!);
        }
      }
      notifyListeners();
    }
  }

  Future<void> signUp(
      String email, String password, String name, String handler) async {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    User? firebaseUser = userCredential.user;
    if (firebaseUser != null) {
      UserModel userModel = UserModel(
        id: firebaseUser.uid,
        isPrivate: false,
        email: email,
        name: name,
        handler: handler,
        bio: '',
        profilePicUrl: '',
        password: '',
        bookmarks: [],
        posts: [],
        followers: [],
        following: [],
      );

      // Create a new user document in Firestore
      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(userModel.toMap());
      // Save user to local database
      await DatabaseHelper().createUser(userModel);

      _userModel = userModel; // Set the UserModel after successful creation
      notifyListeners();
    }
  }

  Future<void> updateUser() async {
    if (_userModel != null) {
      await DatabaseHelper().updateUser(_userModel!);
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    var credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await fetchUserDetails(
        credential.user!.uid); // get user details after signing in
        await fetchUserPosts(credential.user!.uid);
        notifyListeners();
  }

  Future<User?> signInWithGoogle(String handler) async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    final GoogleSignInAuthentication? googleAuth =
        await googleUser?.authentication;

    if (googleAuth?.accessToken != null && googleAuth?.idToken != null) {
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      User? firebaseUser = userCredential.user;

      // Check if a user document already exists for the user
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(firebaseUser!.uid).get();
      if (!doc.exists) {
        // Create a new user model
        UserModel userModel = UserModel(
          id: firebaseUser.uid,
          isPrivate: false,
          email: firebaseUser.email.toString(),
          name: firebaseUser.displayName.toString(),
          handler: handler,
          bio: '',
          profilePicUrl: firebaseUser.photoURL.toString(),
          password: '',
          bookmarks: [],
          posts: [],
          followers: [],
          following: [],
        );

        // Store in Firestore
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(userModel.toMap());
      } else {
        // fetch existing user data
        await fetchUserDetails(firebaseUser.uid);
      }
      return firebaseUser;
    }
    return null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _userModel = null; // Clear user model on sign out
    PostProvider().postsFromFollowers.clear();
    notifyListeners();
  }

  Future<void> togglePrivacy(String uid) async {
    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    // Start a transaction to read and set the new value
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(userRef);
      if (snapshot.exists) {
        bool currentPrivacy = snapshot.get('isPrivate') as bool;
        bool newPrivacy = !currentPrivacy; // Toggle value
        transaction.update(userRef, {'isPrivate': newPrivacy});
      }
    });
  }

  Future<void> acceptFollowRequest(String userId, String followerId) async {
    // Remove the follow request document
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('follow_requests')
        .where('followerId', isEqualTo: followerId)
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        doc.reference.delete();
      }
    });

    // Add the follower to the user's followers list
    await _firestore.collection('users').doc(userId).update({
      'followers': FieldValue.arrayUnion([followerId]),
    });

    // Add the user to the follower's following list
    await _firestore.collection('users').doc(followerId).update({
      'following': FieldValue.arrayUnion([userId]),
    });

    // Optionally: Create a notification for acceptance
    await _firestore.collection('notifications').add({
      'userId': followerId, // The user who sent the follow request
      'type': 'follow_accepted',
      'timestamp': FieldValue.serverTimestamp(),
    });

    notifyListeners();
  }

  Future<void> rejectFollowRequest(String userId, String followerId) async {
    // Remove the follow request document
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('follow_requests')
        .where('followerId', isEqualTo: followerId)
        .get()
        .then((snapshot) {
      for (var doc in snapshot.docs) {
        doc.reference.delete();
      }
    });

    // Optionally: Create a notification for rejection
    await _firestore.collection('notifications').add({
      'userId': followerId, // The user who sent the follow request
      'type': 'follow_rejected',
      'timestamp': FieldValue.serverTimestamp(),
    });

    notifyListeners();
  }

  Future<void> toggleFollow(
      String currentUserId, String profileUserId, bool isFollowing) async {
    final userRef =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);
    final profileUserRef =
        FirebaseFirestore.instance.collection('users').doc(profileUserId);

    // Fetch the profile user's data to check if their account is private
    DocumentSnapshot profileUserSnapshot = await profileUserRef.get();
    final userData = profileUserSnapshot.data() as Map<String, dynamic>;
    final bool isPrivate = userData['isPrivate'];

    if (isFollowing) {
      // Unfollow the user
      await userRef.update({
        'following': FieldValue.arrayRemove([profileUserId]),
      });
      await profileUserRef.update({
        'followers': FieldValue.arrayRemove([currentUserId]),
      });
    } else {
      // Check if the user's account is private
      if (isPrivate) {
        // Send a follow request instead of following directly
        await profileUserRef.collection('follow_requests').add({
          'followerId': currentUserId,
          'timestamp': FieldValue.serverTimestamp(),
        });
      } else {
        // Follow the user directly
        await userRef.update({
          'following': FieldValue.arrayUnion([profileUserId]),
        });
        await profileUserRef.update({
          'followers': FieldValue.arrayUnion([currentUserId]),
        });

        // Create a notification for following
        await FirebaseFirestore.instance.collection('notifications').add({
          'userId': currentUserId, // The user who was followed
          'currentUserId': profileUserId, // The user who followed
          'type': 'follow',
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      fetchUserDetails(currentUserId);
    }

    // Refresh posts and notify listeners
    notifyListeners();
  }

  Future<void> blockUser(String userIdToBlock) async {
    String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    try {
      // Start a transaction to ensure all operations are executed or none at all
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // Get references for both the current user and the user to block
        DocumentReference currentUserRef =
            _firestore.collection('users').doc(currentUserId);
        DocumentReference userToBlockRef =
            _firestore.collection('users').doc(userIdToBlock);

        // Fetch current user's document
        DocumentSnapshot currentUserSnapshot =
            await transaction.get(currentUserRef);
        if (!currentUserSnapshot.exists) return;

        // Fetch the document of the user to block
        DocumentSnapshot userToBlockSnapshot =
            await transaction.get(userToBlockRef);
        if (!userToBlockSnapshot.exists) return;

        // Check for followers and following in the current user
        List<dynamic> currentUserFollowers =
            currentUserSnapshot['followers'] ?? [];
        List<dynamic> currentUserFollowing =
            currentUserSnapshot['following'] ?? [];

        // Check if userIdToBlock is in current user's followers or following lists and remove it
        if (currentUserFollowers.contains(userIdToBlock)) {
          transaction.update(currentUserRef, {
            'followers': FieldValue.arrayRemove([userIdToBlock]),
          });
        }
        if (currentUserFollowing.contains(userIdToBlock)) {
          transaction.update(currentUserRef, {
            'following': FieldValue.arrayRemove([userIdToBlock]),
          });
        }

        // Check if currentUserId is in userIdToBlock's followers or following lists and remove it
        List<dynamic> userToBlockFollowers =
            userToBlockSnapshot['followers'] ?? [];
        List<dynamic> userToBlockFollowing =
            userToBlockSnapshot['following'] ?? [];

        if (userToBlockFollowers.contains(currentUserId)) {
          transaction.update(userToBlockRef, {
            'followers': FieldValue.arrayRemove([currentUserId]),
          });
        }
        if (userToBlockFollowing.contains(currentUserId)) {
          transaction.update(userToBlockRef, {
            'following': FieldValue.arrayRemove([currentUserId]),
          });
        }

        // Block the user
        transaction.set(
            _firestore
                .collection('users')
                .doc(currentUserId)
                .collection('blocked_users')
                .doc(userIdToBlock),
            {'blocked': true});
        debugPrint("User $userIdToBlock has been blocked.");
      });

      await checkBlockStatus(currentUserId, userIdToBlock);
      notifyListeners(); // Notify listeners that the state has changed
    } catch (error) {
      debugPrint("Error blocking user: ${error.toString()}");
    }
  }

  Future<bool> isUserBlockedBy(
      String profileUserId, String currentUserId) async {
    // String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    List<String> blockedUsers = await fetchBlockedUsers(
        currentUserId); // Fetch the block list of the current user
    return blockedUsers.contains(profileUserId);
  }

  Future<List<String>> fetchBlockedUsers(String userId) async {
    List<String> blockedUsers = [];

    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blocked_users')
          .get();
      blockedUsers = snapshot.docs.map((doc) => doc.id).toList();
    } catch (error) {
      debugPrint("Error fetching blocked users: ${error.toString()}");
    }

    return blockedUsers;
  }

  Future<void> unblockUser(String userIdToUnblock) async {
    String currentUserId = FirebaseAuth.instance.currentUser!.uid;

    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('blocked_users')
          .doc(userIdToUnblock) // Using userId as the document ID
          .delete();
      await checkBlockStatus(currentUserId, userIdToUnblock);
      notifyListeners();
    } catch (error) {
      debugPrint("Error unblocking user: ${error.toString()}");
      // Optionally handle or log this error
    }
  }

  Future<void> reportUser(String userId, String report) async {
    String currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore.collection('reported_users').add({
        'userId': userId,
        'reportedBy': currentUserId,
        'report': report,
        'timestamp': FieldValue.serverTimestamp(),
      });
      notifyListeners(); // Notify listeners if needed
    } catch (error) {
      debugPrint("Error reporting postuser: ${error.toString()}");
      // Optionally handle or log this error
    }
  }
}
