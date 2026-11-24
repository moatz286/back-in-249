import 'dart:async';

import 'package:back_in_249/providers/profile_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/providers/post_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/user.dart';
import '../helpers/database_helper.dart';
import 'auth_provider.dart';
import 'database_provider.dart';
import 'notifications_channels.dart';
import 'pages_provider.dart';

// Define the state for UserProvider

class UserState {
  final UserModel? userModel;

  final bool isLoading;
  final List<UserModel> usersResults;
  final List<UserModel> searchResults;
  final String errorMessage;

  UserState({
    this.userModel,
    this.isLoading = false,
    required this.usersResults,
    required this.searchResults,
    this.errorMessage = '',
  });

  UserState copyWith({
    UserModel? userModel,
    bool? isLoading,
    List<UserModel>? usersResults,
    List<UserModel>? searchResults,
    String? errorMessage,
  }) {
    return UserState(
      userModel: userModel ?? this.userModel,
      isLoading: isLoading ?? this.isLoading,
      usersResults: usersResults ?? this.usersResults,
      searchResults: searchResults ?? this.searchResults,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Create a StateNotifier for UserProvider
class UserNotifier extends StateNotifier<UserState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  DatabaseHelper get _dbHelper => _ref.read(databaseHelperProvider);
  late final Ref _ref; // Store the Ref

// Cache for user data
  final Map<String, UserModel> _userCache = {};
  // Cache for blocked users
  final Map<String, List<String>> _blockedUsersCache = {};
  // Cache for search results
  final Map<String, List<UserModel>> _searchCache = {};
  // Cache for user posts
  final Map<String, List<Map<String, dynamic>>> _postsCache = {};
  UserNotifier(this._ref)
      : super(UserState(usersResults: [], searchResults: []));
  Future<void> initializeUser(String? uid) async {
    if (kIsWeb) {
      await _initializeFirebaseAuth();
      // Handle web redirect return after auth initialization
      await _handleWebRedirectReturn();
    }
    // Load current user if available
    if (uid != null) {
      await fetchUserDetails(_auth.currentUser!.uid);
    } else {
      state = state.copyWith(userModel: null);
    }
  }

// Add this method to handle web redirect return
  Future<void> _handleWebRedirectReturn() async {
    if (kIsWeb) {
      try {
        // Check if we're returning from a redirect
        final userCredential = await FirebaseAuth.instance.getRedirectResult();
        if (userCredential.user != null) {
          // User signed in via redirect - we need to handle this
          debugPrint(
              'User signed in via redirect: ${userCredential.user?.email}');

          final user = userCredential.user!;
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (!userDoc.exists) {
          } else {
            // Existing user - fetch details
            await fetchUserDetails(user.uid);
          }
        }
      } catch (e) {
        debugPrint('Redirect result error: $e');
      }
    }
  }

  Future<User?> _initializeFirebaseAuth() async {
    if (kIsWeb) {
      // Create a completer to wait for the first auth state change
      final completer = Completer<User?>();
      final auth = FirebaseAuth.instance;

      // Declare subscription before use
      late final StreamSubscription<User?> subscription;
      // Listen for the first auth state change
      subscription = auth.authStateChanges().listen((user) {
        if (!completer.isCompleted) {
          subscription.cancel(); // Cancel after first event
          completer.complete(user);
        }
      });

      // Add timeout (5 seconds) in case auth state never comes
      Future.delayed(Duration(seconds: 5), () {
        if (!completer.isCompleted) {
          subscription.cancel();
          completer.complete(null);
        }
      });

      return await completer.future;
    } else {
      // For mobile, return current user immediately
      return FirebaseAuth.instance.currentUser;
    }
  }

  Future<void> searchUsers(String query) async {
    try {
      if (query.isEmpty) {
        state = state.copyWith(searchResults: [], isLoading: false);
        return;
      }
      if (!_searchCache.containsKey(query)) {
        state = state.copyWith(isLoading: true);
      }
      // Check cache first
      if (_searchCache.containsKey(query)) {
        state = state.copyWith(
            searchResults: _searchCache[query]!,
            isLoading: false); // Set isLoading to false
        return;
      }

      // Convert query to lowercase for case-insensitive search
      final searchTerm = query.toLowerCase();

      // Search by name
      final nameQuery = _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: searchTerm)
          .where('name', isLessThan: '${searchTerm}z')
          .limit(10);

      // Search by handler
      final handlerQuery = _firestore
          .collection('users')
          .where('handler', isGreaterThanOrEqualTo: searchTerm)
          .where('handler', isLessThan: '${searchTerm}z')
          .limit(10);

      // Execute both queries in parallel
      final [nameResults, handlerResults] = await Future.wait([
        nameQuery.get(),
        handlerQuery.get(),
      ]);

      // Combine and deduplicate results
      final allDocs = [...nameResults.docs, ...handlerResults.docs];
      final uniqueUsers = <String, UserModel>{};

      for (final doc in allDocs) {
        final user = UserModel.fromMap(doc.data());
        if (!uniqueUsers.containsKey(user.id)) {
          uniqueUsers[user.id] = user;
        }
      }

      final searchResults = uniqueUsers.values.toList();

      // Sort by relevance (exact matches first)
      searchResults.sort((a, b) {
        final aNameMatch = a.name.toLowerCase().startsWith(searchTerm);
        final bNameMatch = b.name.toLowerCase().startsWith(searchTerm);
        final aHandlerMatch = a.handler.toLowerCase().startsWith(searchTerm);
        final bHandlerMatch = b.handler.toLowerCase().startsWith(searchTerm);

        if (aNameMatch && !bNameMatch) return -1;
        if (!aNameMatch && bNameMatch) return 1;
        if (aHandlerMatch && !bHandlerMatch) return -1;
        if (!aHandlerMatch && bHandlerMatch) return 1;
        return 0;
      });

      // Update cache
      _searchCache[query] = searchResults;

      state = state.copyWith(searchResults: searchResults, isLoading: false);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  Future<bool> isFollowing(String currentUserId, String targetUserId) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(targetUserId).get();
      if (userDoc.exists) {
        final user = userDoc.data() as Map<String, dynamic>? ?? {};
        final followers = user['followers'] as List<dynamic>? ?? [];
        return followers.contains(currentUserId);
      }
      return false;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> getUsers(List<String> ids) async {
    try {
      state = state.copyWith(isLoading: true);

      // Check cache for each user
      final cachedUsers = ids
          .where((id) => _userCache.containsKey(id))
          .map((id) => _userCache[id]!)
          .toList();
      final uncachedIds =
          ids.where((id) => !_userCache.containsKey(id)).toList();

      if (uncachedIds.isEmpty) {
        state = state.copyWith(
          usersResults: cachedUsers,
          isLoading: false,
        );
        return;
      }

      // Fetch uncached users in batches to avoid too many simultaneous requests
      const batchSize = 10;
      final batches = <List<String>>[];

      for (var i = 0; i < uncachedIds.length; i += batchSize) {
        batches.add(uncachedIds.sublist(
            i,
            i + batchSize > uncachedIds.length
                ? uncachedIds.length
                : i + batchSize));
      }

      final uncachedUsers = <UserModel>[];

      for (final batch in batches) {
        final users = await Future.wait(batch.map((id) async {
          DocumentSnapshot<Map<String, dynamic>> userDoc =
              await _firestore.collection('users').doc(id).get();
          if (userDoc.exists) {
            final user = UserModel.fromMap(userDoc.data()!);
            _userCache[id] = user; // Add to cache
            return user;
          }
          return null; // Or handle missing users appropriately
        }));

        uncachedUsers.addAll(
            users.whereType<UserModel>().where((user) => user.id.isNotEmpty));
      }

      state = state.copyWith(
        usersResults: [...cachedUsers, ...uncachedUsers],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<void> fetchUserDetails(String uid, {bool forceRefresh = false}) async {
    try {
      if (uid.isEmpty) return;

      state = state.copyWith(isLoading: true);

      // Check memory cache first
      if (!forceRefresh && _userCache.containsKey(uid)) {
        state = state.copyWith(
          userModel: _userCache[uid],
          isLoading: false,
        );
        return;
      }

      // Check local database
      if (!forceRefresh) {
        UserModel? localUser = await _dbHelper.readUser(uid);
        if (localUser != null) {
          _userCache[uid] = localUser; // Add to memory cache
          state = state.copyWith(
            userModel: localUser,
            isLoading: false,
          );
          return;
        }
      }

      // Fetch from Firestore
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists && userDoc.data() != null) {
        final userModel = UserModel.fromMap(userDoc.data()!);
        await _dbHelper.createUser(userModel); // Update local database
        _userCache[uid] = userModel; // Add to memory cache

        state = state.copyWith(
          userModel: userModel,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          errorMessage: 'User not found',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<List<String>> fetchBlockedUsers(String userId) async {
    try {
      // Check cache first
      if (_blockedUsersCache.containsKey(userId)) {
        return _blockedUsersCache[userId]!;
      }

      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('blocked_users')
          .limit(1000) // Set a reasonable limit
          .get();

      final blockedUsers = snapshot.docs.map((doc) => doc.id).toList();

      // Update cache
      _blockedUsersCache[userId] = blockedUsers;

      return blockedUsers;
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error fetching blocked users: ${error.toString()}");
      return [];
    }
  }

  // Clear caches when needed
  void clearCache() {
    _userCache.clear();
    _blockedUsersCache.clear();
    _searchCache.clear();
    _postsCache.clear();
  }

  @override
  void dispose() {
    clearCache();
    super.dispose();
  }

  Future<void> signUp(
      String email, String password, String name, String handler) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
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

        try {
          await _firestore
              .collection('users')
              .doc(firebaseUser.uid)
              .set(userModel.toMap());
        } catch (e) {
          state = state.copyWith(errorMessage: e.toString());
        }

        await DatabaseHelper().createUser(userModel);
        state = state.copyWith(userModel: userModel);
      }
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateUser() async {
    if (state.userModel != null) {
      await DatabaseHelper().updateUser(state.userModel!);
    }
  }

  Future<void> signIn(String email, String password) async {
    var credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await fetchUserDetails(credential.user!.uid);
    // await fetchUserPosts(credential.user!.uid);
    // if(!isSkiaWeb) {
    await NotificationsServices.saveFCMTokenToServer(credential.user!.uid);
    // }
  }

Future<void> signInWithGoogle(String handler, WidgetRef ref,
      {BuildContext? context}) async {
    try {
      UserCredential? userCredential;

      if (kIsWeb) {
        // ===== WEB IMPLEMENTATION =====
        debugPrint('Starting Google sign-in on web...');
        
        // Create GoogleAuthProvider
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        
        // Add scopes if needed
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        
        // Set custom parameters
        googleProvider.setCustomParameters({
          'prompt': 'select_account',
        });

        // Use signInWithPopup for web
        userCredential = await _auth.signInWithPopup(googleProvider);
        
        debugPrint('Web Google sign-in completed successfully');
      } else {
        // ===== MOBILE IMPLEMENTATION =====
        debugPrint('Starting Google sign-in on mobile...');
        
        // Use signInWithProvider for mobile (Android/iOS)
        userCredential = await _auth.signInWithProvider(GoogleAuthProvider());
        
        debugPrint('Mobile Google sign-in completed successfully');
      }

      // ===== POST-AUTHENTICATION LOGIC =====
      if (userCredential.user != null) {
        await _handleSuccessfulSignIn(userCredential, handler, ref);
        
        // Show success message
        if (context != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Signed in successfully!')),
          );
        }
      } else {
        throw Exception('Google sign-in returned null user');
      }
      
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException during Google sign-in: ${e.code} - ${e.message}');
      if (context == null || !context.mounted) return;
      _handleAuthError(e, context);
    } catch (e) {
      debugPrint('General error during Google sign-in: $e');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: ${e.toString()}')),
        );
      }
    }
  }

  // Enhanced error handling for auth errors
  void _handleAuthError(FirebaseAuthException e, BuildContext? context) {
    debugPrint('Auth Error: ${e.code} - ${e.message}');

    if (context != null && context.mounted) {
      String message = 'Sign-in failed';
      
      switch (e.code) {
        case 'account-exists-with-different-credential':
          message = 'An account already exists with the same email address but different sign-in credentials.';
          break;
        case 'invalid-credential':
          message = 'The sign-in credential is invalid or has expired.';
          break;
        case 'operation-not-allowed':
          message = 'Google sign-in is not enabled. Please contact support.';
          break;
        case 'user-disabled':
          message = 'This user account has been disabled.';
          break;
        case 'user-not-found':
          message = 'No user found with these credentials.';
          break;
        case 'wrong-password':
          message = 'Incorrect password. Please try again.';
          break;
        case 'invalid-verification-code':
          message = 'The verification code is invalid.';
          break;
        case 'invalid-verification-id':
          message = 'The verification ID is invalid.';
          break;
        case 'quota-exceeded':
          message = 'Too many sign-in attempts. Please try again later.';
          break;
        case 'popup-blocked':
          message = 'The sign-in popup was blocked. Please allow popups for this site.';
          break;
        case 'popup-closed-by-user':
          message = 'Sign-in was cancelled. Please try again.';
          break;
        case 'cancelled-popup-request':
          message = 'Only one sign-in request can be active at a time.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = 'Sign-in failed: ${e.message}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // Enhanced successful sign-in handler
  Future<void> _handleSuccessfulSignIn(
    UserCredential userCredential,
    String handler,
    WidgetRef ref,
  ) async {
    final firebaseUser = userCredential.user!;
    debugPrint('Handling successful sign-in for user: ${firebaseUser.uid}');
    
    try {
      // Check if user exists in Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        debugPrint('Creating new user document in Firestore...');
        
        // Create new user document
        final userModel = UserModel(
          id: firebaseUser.uid,
          isPrivate: false,
          email: firebaseUser.email ?? "",
          name: firebaseUser.displayName ?? "Google User",
          handler: handler.isNotEmpty ? handler : _generateDefaultHandler(firebaseUser),
          bio: '',
          profilePicUrl: firebaseUser.photoURL ?? "",
          password: '', // Not needed for Google sign-in
          bookmarks: [],
          posts: [],
          followers: [],
          following: [],
        );

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(userModel.toMap());

        debugPrint('New user document created successfully');
        
        // Update local state and database
        await fetchUserDetails(firebaseUser.uid);
        await DatabaseHelper().createUser(userModel);
        state = state.copyWith(userModel: userModel);
      } else {
        debugPrint('User document already exists, fetching details...');
        // Existing user - fetch and update details
        await fetchUserDetails(firebaseUser.uid);
      }

      // Save FCM token for notifications
      debugPrint('Saving FCM token...');
      await NotificationsServices.saveFCMTokenToServer(firebaseUser.uid);
      debugPrint('FCM token saved successfully');

    } catch (e) {
      debugPrint('Error in _handleSuccessfulSignIn: $e');
      rethrow;
    }
  }

  // Helper method to generate default handler
  String _generateDefaultHandler(User user) {
    final baseName = user.displayName?.replaceAll(' ', '').toLowerCase() ?? 
                    user.email?.split('@').first ?? 
                    'user';
    return '$baseName${user.uid.substring(0, 6)}';
  }

  // Enhanced web redirect handler
  Future<void> handleWebRedirectReturn(WidgetRef ref) async {
    if (kIsWeb) {
      try {
        debugPrint('Checking for web redirect result...');
        
        // Check if we're returning from a redirect
        final userCredential = await FirebaseAuth.instance.getRedirectResult();
        
        if (userCredential.user != null) {
          debugPrint('User signed in via redirect: ${userCredential.user!.uid}');
          
          // User signed in via redirect - handle the successful sign-in
          await _handleSuccessfulSignIn(userCredential, '', ref);
        } else {
          debugPrint('No user found in redirect result');
        }
      } catch (e) {
        debugPrint('Redirect result error: $e');
        // Don't throw here as this might be called on every app startup
      }
    }
  }

//   Future<void> signInWithGoogle(String handler, WidgetRef ref,
//       {BuildContext? context}) async {
//     try {
//       UserCredential? userCredential;

//       // ===== MOBILE IMPLEMENTATION =====
//       // Use FirebaseAuth's native mobile flow
//       userCredential =
//           await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());

//       // ===== POST-AUTHENTICATION LOGIC =====
//       await _handleSuccessfulSignIn(userCredential, handler, ref);
//     } on FirebaseAuthException catch (e) {
//       if (context != null && context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Sign-in failed: ${e.message}')),
//         );
//         _handleAuthError(e, context);
//       }
//     } catch (e) {
//       if (context != null && context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Sign-in failed: ${e.toString()}')),
//         );
//       }
//     }
//   }

// // Handle successful authentication (shared for web popup and mobile deep link)
//   Future<void> _handleSuccessfulSignIn(
//     UserCredential? userCredential,
//     String handler,
//     WidgetRef ref,
//   ) async {
//     if (userCredential?.user == null) return;

//     final firebaseUser = userCredential!.user!;
//     final userDoc = await FirebaseFirestore.instance
//         .collection('users')
//         .doc(firebaseUser.uid)
//         .get();

//     if (!userDoc.exists) {
//       final userModel = UserModel(
//         id: firebaseUser.uid,
//         isPrivate: false,
//         email: firebaseUser.email ?? "",
//         name: firebaseUser.displayName ?? "",
//         handler: handler,
//         bio: '',
//         profilePicUrl: firebaseUser.photoURL ?? "",
//         password: '',
//         bookmarks: [],
//         posts: [],
//         followers: [],
//         following: [],
//       );

//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(firebaseUser.uid)
//           .set(userModel.toMap());

//       await fetchUserDetails(firebaseUser.uid);
//       await DatabaseHelper().createUser(userModel);
//       state = state.copyWith(userModel: userModel);
//     }
//     // if(!isSkiaWeb) {
//     await NotificationsServices.saveFCMTokenToServer(firebaseUser.uid);
//     // }
//   }

// // Handle auth errors
//   void _handleAuthError(FirebaseAuthException e, BuildContext? context) {
//     debugPrint('Auth Error: ${e.code} - ${e.message}');

//     if (context != null && context.mounted) {
//       String message = 'Sign-in failed';
//       switch (e.code) {
//         case 'account-exists-with-different-credential':
//           message = 'Account already exists with different credentials';
//           break;
//         case 'popup-closed-by-user':
//           message = 'Sign-in window was closed';
//           break;
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     }
//   }

// // Add this method to your UserNotifier class
//   Future<void> handleWebRedirectReturn(WidgetRef ref) async {
//     if (kIsWeb) {
//       try {
//         // Check if we're returning from a redirect
//         final userCredential = await FirebaseAuth.instance.getRedirectResult();
//         if (userCredential.user != null) {
//           // User signed in via redirect - handle the successful sign-in
//           await _handleSuccessfulSignIn(userCredential, '', ref);
//         }
//       } catch (e) {
//         debugPrint('Redirect result error: $e');
//       }
//     }
//   }

  Future<void> signOut(WidgetRef ref) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId != null) {
        // Get the user's valid post IDs from Firestore
        final postsSnapshot = await _firestore
            .collection('posts')
            .where('userId', isEqualTo: currentUserId)
            .get();

        final validPostIds = postsSnapshot.docs.map((doc) => doc.id).toList();

        // Clean up local database
        await _dbHelper.cleanUpPosts(validPostIds);
      }
      ref.read(pageControllerProvider.notifier).setPage(0);

      ref
          .read(pageControllerProvider.notifier)
          .reset(); // Reset the PageController
      await _auth.signOut();
      if (currentUserId != null) {
        await NotificationsServices.deleteFCMTokenFromServer(currentUserId);
      }
      clearCache();
      state = UserState(
        searchResults: [],
        usersResults: [],
      );
      // userPosts: []); // Reset the user state
      ref.read(postProvider.notifier).reset();
    } catch (e) {
      state = state.copyWith(errorMessage: 'Error during logout: $e');
    }
  }

  Future<void> togglePrivacy(String uid) async {
    final userRef = _firestore.collection('users').doc(uid);
    await _firestore.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(userRef);
      if (snapshot.exists) {
        bool currentPrivacy = snapshot.get('isPrivate') as bool;
        bool newPrivacy = !currentPrivacy;
        transaction.update(userRef, {'isPrivate': newPrivacy});
      }
    });
  }

  Future<void> acceptFollowRequest(String userId, String followerId) async {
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

    await _firestore.collection('users').doc(userId).update({
      'followers': FieldValue.arrayUnion([followerId]),
    });

    await _firestore.collection('users').doc(followerId).update({
      'following': FieldValue.arrayUnion([userId]),
    });

    final creatorDoc = await _firestore.collection('users').doc(userId).get();
    final creatorData = creatorDoc.data() ?? {};

    NotificationsServices.sendFollowAcceptanceNotification(
        senderId: userId,
        receiverId: followerId,
        senderName: creatorData['name']);
  }

  Future<void> rejectFollowRequest(String userId, String followerId) async {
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
  }

  Future<void> toggleFollow(dynamic userIdOrIds) async {
    if (userIdOrIds is String) {
      await _toggleSingleFollow(userIdOrIds);
    } else if (userIdOrIds is List<String>) {
      await _toggleBulkFollow(userIdOrIds);
    } else {
      throw ArgumentError('toggleFollow accepts either String or List<String>');
    }
  }

  Future<void> _toggleSingleFollow(String profileUserId) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) return;

      final userRef = _firestore.collection('users').doc(currentUserId);
      final profileUserRef = _firestore.collection('users').doc(profileUserId);

      DocumentSnapshot profileUserSnapshot = await profileUserRef.get();
      final userData =
          profileUserSnapshot.data() as Map<String, dynamic>? ?? {};
      final bool isPrivate = userData['isPrivate'];
      final bool isFollowing1 = await isFollowing(currentUserId, profileUserId);

      if (isFollowing1) {
        // Unfollow logic
        await userRef.update({
          'following': FieldValue.arrayRemove([profileUserId]),
        });
        await profileUserRef.update({
          'followers': FieldValue.arrayRemove([currentUserId]),
        });
      } else {
        if (isPrivate) {
          // Private account follow request logic
          await profileUserRef.collection('follow_requests').add({
            'followerId': currentUserId,
            'timestamp': FieldValue.serverTimestamp(),
          });

          final creatorDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final creatorData = creatorDoc.data() ?? {};

          // Create notification
          NotificationsServices.sendFollowRequestNotification(
            senderId: currentUserId,
            receiverId: profileUserId,
            senderName: creatorData['name'],
          );
        } else {
          // Public account follow logic
          await userRef.update({
            'following': FieldValue.arrayUnion([profileUserId]),
          });
          await profileUserRef.update({
            'followers': FieldValue.arrayUnion([currentUserId]),
          });

          final creatorDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final creatorData = creatorDoc.data() ?? {};
          // Create notification
          NotificationsServices.sendNewFollowerNotification(
            senderId: currentUserId,
            receiverId: profileUserId,
            senderName: creatorData['name'],
          );
        }
      }
      await fetchUserDetails(currentUserId);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error toggling follow: ${error.toString()}");
    }
  }

  Future<void> _toggleBulkFollow(List<String> userIds) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) return;

      final userRef = _firestore.collection('users').doc(currentUserId);
      final batch = _firestore.batch();

      // First get all the users' privacy statuses
      final usersSnapshots = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: userIds)
          .get();

      final privateUsers = <String>[];
      final publicUsers = <String>[];

      for (final doc in usersSnapshots.docs) {
        final userData = doc.data();
        if (userData['isPrivate'] == true) {
          privateUsers.add(doc.id);
        } else {
          publicUsers.add(doc.id);
        }
      }

      // Update current user's following list
      batch.update(userRef, {
        'following': FieldValue.arrayUnion(publicUsers),
      });

      // Update public users' followers lists
      for (final userId in publicUsers) {
        final profileUserRef = _firestore.collection('users').doc(userId);
        batch.update(profileUserRef, {
          'followers': FieldValue.arrayUnion([currentUserId]),
        });
      }

      // Commit the batch for public users
      await batch.commit();

      // Handle private users with follow requests
      final currentUserDoc = await userRef.get();
      final currentUserData = currentUserDoc.data() as Map<String, dynamic>;

      for (final userId in privateUsers) {
        final profileUserRef = _firestore.collection('users').doc(userId);

        // Add follow request
        await profileUserRef.collection('follow_requests').add({
          'followerId': currentUserId,
          'timestamp': FieldValue.serverTimestamp(),
        });
        NotificationsServices.sendFollowRequestNotification(
          senderId: currentUserId,
          receiverId: userId,
          senderName: currentUserData['name'],
        );
      }

      // Refresh user details
      await fetchUserDetails(currentUserId);
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error toggling follow: ${error.toString()}");
    }
  }

  Future<void> blockUser(String userIdToBlock) async {
    String currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore.runTransaction((transaction) async {
        DocumentReference currentUserRef =
            _firestore.collection('users').doc(currentUserId);
        DocumentReference userToBlockRef =
            _firestore.collection('users').doc(userIdToBlock);

        DocumentSnapshot currentUserSnapshot =
            await transaction.get(currentUserRef);
        DocumentSnapshot userToBlockSnapshot =
            await transaction.get(userToBlockRef);

        if (currentUserSnapshot.exists && userToBlockSnapshot.exists) {
          List<dynamic> currentUserFollowers =
              currentUserSnapshot['followers'] ?? [];
          List<dynamic> currentUserFollowing =
              currentUserSnapshot['following'] ?? [];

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

          transaction.set(
              _firestore
                  .collection('users')
                  .doc(currentUserId)
                  .collection('blocked_users')
                  .doc(userIdToBlock),
              {'blocked': true});
        }
      });
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error blocking user: ${error.toString()}");
    }
  }

  Future<bool> isUserBlockedBy(
      String profileUserId, String currentUserId) async {
    List<String> blockedUsers = await fetchBlockedUsers(currentUserId);
    return blockedUsers.contains(profileUserId);
  }

  Future<List<UserModel>> getSignupSuggestions() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        debugPrint('No current user for signup suggestions');
        return [];
      }

      debugPrint('Fetching signup suggestions...');

      // Get random active users (excluding current user)
      QuerySnapshot<Map<String, dynamic>> usersSnapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, isNotEqualTo: currentUserId)
          .limit(20)
          .get();

      debugPrint(
          'Found ${usersSnapshot.docs.length} users in signup suggestions');

      final suggestions = usersSnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();

      return suggestions;
    } catch (e) {
      debugPrint('Error in getSignupSuggestions: $e');
      return [];
    }
  }

  Future<List<UserModel>> getSmartSuggestions() async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        debugPrint('No current user for smart suggestions');
        return [];
      }

      debugPrint('Fetching smart suggestions...');

      // Get current user's following list
      final currentUserDoc =
          await _firestore.collection('users').doc(currentUserId).get();
      if (!currentUserDoc.exists) {
        debugPrint('Current user document not found for smart suggestions');
        return await getSignupSuggestions();
      }

      final following =
          List<String>.from(currentUserDoc.get('following') ?? []);

      if (following.isEmpty) {
        debugPrint('User is not following anyone, using basic suggestions');
        return await getSignupSuggestions();
      }

      // Get users followed by people you follow (2nd degree connections)
      final followingUsers = await _firestore
          .collection('users')
          .where(FieldPath.documentId,
              whereIn:
                  following.length > 10 ? following.sublist(0, 10) : following)
          .get();

      debugPrint('Found ${followingUsers.docs.length} users in following list');

      final secondDegreeUserIds = <String>{};

      for (final doc in followingUsers.docs) {
        final userFollowers = List<String>.from(doc.get('followers') ?? []);
        for (final followerId in userFollowers) {
          if (followerId != currentUserId && !following.contains(followerId)) {
            secondDegreeUserIds.add(followerId);
          }
        }
      }

      debugPrint(
          'Found ${secondDegreeUserIds.length} second degree connections');

      final suggestions = <UserModel>[];

      if (secondDegreeUserIds.isNotEmpty) {
        final userIdsList = secondDegreeUserIds.toList();
        for (var i = 0; i < userIdsList.length; i += 10) {
          final batch = userIdsList.sublist(
            i,
            i + 10 > userIdsList.length ? userIdsList.length : i + 10,
          );

          final users = await _firestore
              .collection('users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          suggestions
              .addAll(users.docs.map((doc) => UserModel.fromMap(doc.data())));
        }
      }

      debugPrint('After second degree, have ${suggestions.length} suggestions');

      // If we need more suggestions, add random users
      if (suggestions.length < 10) {
        final needed = 10 - suggestions.length;
        debugPrint('Need more random users');

        final randomUsers = await _firestore
            .collection('users')
            .where(FieldPath.documentId, isNotEqualTo: currentUserId)
            .limit(needed)
            .get();

        final existingIds = suggestions.map((u) => u.id).toSet();
        final newSuggestions = randomUsers.docs
            .where((doc) =>
                !existingIds.contains(doc.id) && !following.contains(doc.id))
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList();

        suggestions.addAll(newSuggestions);
        debugPrint('Added ${newSuggestions.length} random users');
      }

      debugPrint('Final suggestions count: ${suggestions.length}');
      return suggestions.take(10).toList(); // Return max 10 suggestions
    } catch (e) {
      debugPrint('Error in getSmartSuggestions: $e');
      // Fallback to basic suggestions
      return await getSignupSuggestions();
    }
  }

  Future<List<UserModel>> getSuggestions({bool forceBasic = false}) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) {
        debugPrint('No current user ID');
        return [];
      }

      // Use basic suggestions for new users, smart suggestions for others
      if (forceBasic) {
        debugPrint('Using basic suggestions');
        return await getSignupSuggestions();
      }

      final currentUserDoc =
          await _firestore.collection('users').doc(currentUserId).get();
      if (!currentUserDoc.exists) {
        debugPrint('Current user document not found');
        return await getSignupSuggestions();
      }

      final following =
          List<String>.from(currentUserDoc.get('following') ?? []);

      // Use basic suggestions for new users (less than 3 follows)
      if (following.length < 3) {
        debugPrint('User has less than 3 follows, using basic suggestions');
        return await getSignupSuggestions();
      }

      debugPrint(
          'User has ${following.length} follows, using smart suggestions');
      return await getSmartSuggestions();
    } catch (e) {
      debugPrint('Error in getSuggestions: $e');
      // Fallback to basic suggestions on error
      return await getSignupSuggestions();
    }
  }

  Future<void> unblockUser(String userIdToUnblock) async {
    String currentUserId = _auth.currentUser!.uid;
    try {
      await _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('blocked_users')
          .doc(userIdToUnblock)
          .delete();
      final userToUnblock =
          _ref.read(profileProvider(userIdToUnblock).notifier);
      await userToUnblock.checkBlockStatus();
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error unblocking user: ${error.toString()}");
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
    } catch (error) {
      state = state.copyWith(
          errorMessage: "Error reporting user: ${error.toString()}");
    }
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  // Instantiate the Notifier with the Ref.
  final notifier = UserNotifier(ref);
  ref.watch(authStateChangesProvider).when(
    loading: () {
      // Don't do anything yet, Firebase is still checking local storage.
    },
    error: (e, s) {
      // Log error, keep default state.
    },
    data: (user) async {
      await notifier.initializeUser(user?.uid);
    },
  );

  return notifier;
});
