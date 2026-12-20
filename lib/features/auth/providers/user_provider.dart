import 'dart:async';

import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/features/auth/services/email_verification.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:back_in_249/models/user.dart';
import 'package:back_in_249/data/local/database_helper.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/data/local/database_provider.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/core/navigation/pages_provider.dart';
import 'package:back_in_249/core/providers/account_reset.dart';
import 'package:back_in_249/features/feed/services/images_preloader.dart' show RootKey;

/// Handlers are stored lowercase, without spaces or '@' (the same rules the
/// edit-profile form enforces).
String normalizeHandler(String input) =>
    input.replaceAll('@', '').replaceAll(RegExp(r'\s+'), '').toLowerCase();

// Define the state for UserProvider

class UserState {
  final UserModel? userModel;

  final bool isLoading;
  final String errorMessage;

  UserState({
    this.userModel,
    this.isLoading = false,
    this.errorMessage = '',
  });

  UserState copyWith({
    UserModel? userModel,
    bool? isLoading,
    String? errorMessage,
  }) {
    return UserState(
      userModel: userModel ?? this.userModel,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// Handles auth (sign up/in/out, web redirect) and the current user's own
// identity/profile document. Follow/block/report live in
// features/profile/providers/user_relations_provider.dart, and search/
// suggestions live in features/profile/providers/user_discovery_provider.dart
// -- both split out of what used to be one file mixing all of this together.
class UserNotifier extends StateNotifier<UserState> {
  // Resolved lazily (rather than as eager field initializers) so tests can
  // inject fakes via the constructor without ever touching the real
  // Firebase singletons.
  FirebaseAuth? _authOverride;
  FirebaseFirestore? _firestoreOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  DatabaseHelper get _dbHelper => _ref.read(databaseHelperProvider);
  late final Ref _ref; // Store the Ref

  // Cache for user data
  final Map<String, UserModel> _userCache = {};

  UserNotifier(this._ref, {FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore,
        _lastState = UserState(),
        super(UserState());

  // Last state seen by this notifier, kept so reads still work after disposal.
  UserState _lastState;

  Future<void> initializeUser(String? uid) async {
    if (kIsWeb) {
      await _initializeFirebaseAuth();
      // Handle web redirect return after auth initialization
      await _handleWebRedirectReturn();
    }
    // Load current user if available
    if (uid != null) {
      await fetchUserDetails(uid);
    } else {
      state = state.copyWith(userModel: null);
    }
  }

// Add this method to handle web redirect return
  Future<void> _handleWebRedirectReturn() async {
    if (kIsWeb) {
      try {
        // Check if we're returning from a redirect
        final userCredential = await _auth.getRedirectResult();
        if (userCredential.user != null) {
          // User signed in via redirect - we need to handle this
          debugPrint(
              'User signed in via redirect: ${userCredential.user?.email}');

          final user = userCredential.user!;
          final userDoc = await _firestore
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

      // Declare subscription before use
      late final StreamSubscription<User?> subscription;
      // Listen for the first auth state change
      subscription = _auth.authStateChanges().listen((user) {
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
      return _auth.currentUser;
    }
  }

  Future<void> fetchUserDetails(String uid, {bool forceRefresh = false}) async {
    try {
      if (uid.isEmpty) return;
      _watchOwnDoc(uid);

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

  // Clear caches when needed
  void clearCache() {
    _userCache.clear();
  }

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _ownDocSub;
  String? _watchedUid;

  /// Keeps the signed-in user's own profile live. Other people change it
  /// (they accept your follow request, follow you, ...), and without this the
  /// follow buttons kept showing "Requested" until the app was restarted.
  void _watchOwnDoc(String uid) {
    if (_watchedUid == uid || uid != _auth.currentUser?.uid) return;
    _ownDocSub?.cancel();
    _watchedUid = uid;
    _ownDocSub = _firestore.collection('users').doc(uid).snapshots().listen(
      (doc) async {
        final data = doc.data();
        if (!mounted || data == null || doc.metadata.isFromCache) return;
        try {
          final model = UserModel.fromMap(data);
          _userCache[uid] = model;
          state = state.copyWith(userModel: model);
          await _dbHelper.createUser(model);
        } catch (e) {
          debugPrint('Own profile stream error: $e');
        }
      },
      onError: (Object e) => debugPrint('Own profile stream error: $e'),
    );
  }

  void _stopWatchingOwnDoc() {
    _ownDocSub?.cancel();
    _ownDocSub = null;
    _watchedUid = null;
  }

  // The auth-state change that follows a successful sign-in rebuilds
  // [userProvider] and disposes this notifier while sign-in is still running
  // (saving FCM token, loading the profile). StateNotifier asserts (in debug
  // builds) on both reads and writes after disposal, so serve the last state
  // and ignore writes instead, letting the rest of the sign-in work finish.
  @override
  UserState get state => mounted ? (_lastState = super.state) : _lastState;

  @override
  set state(UserState value) {
    _lastState = value;
    if (mounted) super.state = value;
  }

  @override
  void dispose() {
    _stopWatchingOwnDoc();
    clearCache();
    super.dispose();
  }

  /// Creates the account and its profile. Throws [FirebaseAuthException] for
  /// auth problems (email already in use, weak password, ...) so the form can
  /// show them; if the profile can't be saved the just-created auth account is
  /// removed again, so a failed sign-up never leaves an account without a
  /// profile (which would then fail every later sign-in with "User not found").
  Future<void> signUp(
      String email, String password, String name, String handler) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final firebaseUser = userCredential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(
          code: 'unknown', message: 'Sign-up returned no user.');
    }

    final userModel = UserModel(
      id: firebaseUser.uid,
      isPrivate: false,
      email: email,
      name: name,
      handler: normalizeHandler(handler),
      bio: '',
      profilePicUrl: '',
      password: '',
      bookmarks: [],
      posts: [],
      followers: [],
      following: [],
    );

    try {
      await _firestore.collection('users').doc(firebaseUser.uid).set({
        ...userModel.toMap(),
        'nameLower': name.toLowerCase(),
      });
    } catch (e) {
      try {
        await firebaseUser.delete();
      } catch (_) {
        // Best effort: the user can still retry sign-up or sign in.
      }
      state = state.copyWith(errorMessage: e.toString());
      rethrow;
    }

    await DatabaseHelper().createUser(userModel);
    state = state.copyWith(userModel: userModel);

    // Not awaited: the notifications server can take ~1 minute to wake up and
    // sign-up shouldn't wait for it.
    unawaited(NotificationsServices.saveFCMTokenToServer(firebaseUser.uid)
        .catchError((Object e) => debugPrint('FCM token save failed: $e')));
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
    // After an email change the account has the new address but the profile
    // still has the old one; the own-profile stream picks up the fix.
    unawaited(syncProfileEmail(
        _firestore, credential.user!.uid, credential.user!.email));
    // await fetchUserPosts(credential.user!.uid);
    // if(!isSkiaWeb) {
    await NotificationsServices.saveFCMTokenToServer(credential.user!.uid);
    // }
  }

Future<void> signInWithGoogle(String handler, WidgetRef ref,
      {BuildContext? context}) async {
    // Say so plainly when there's no connection, instead of letting Firebase
    // fail with a vague "internal error".
    if (!ref.read(internetConnectionProvider)) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context)!.noInternetSignIn)));
      }
      return;
    }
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
            SnackBar(
                content:
                    Text(AppLocalizations.of(context)!.signedInSuccess)),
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
          SnackBar(
              content: Text(
                  '${AppLocalizations.of(context)!.signInFailed}: ${e.toString()}')),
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
          message = AppLocalizations.of(context)!.noInternetSignIn;
          break;
        default:
          // Firebase reports a dropped connection mid-request as a vague
          // "internal error" -- say it's the connection.
          message = (e.message ?? '').toLowerCase().contains('internal error')
              ? AppLocalizations.of(context)!.noInternetSignIn
              : 'Sign-in failed: ${e.message}';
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

        await _firestore.collection('users').doc(firebaseUser.uid).set({
          ...userModel.toMap(),
          'nameLower': userModel.name.toLowerCase(),
        });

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
    final raw = user.displayName ?? user.email?.split('@').first ?? 'user';
    final baseName = normalizeHandler(raw);
    return '${baseName.isEmpty ? 'user' : baseName}${user.uid.substring(0, 6).toLowerCase()}';
  }

  // Enhanced web redirect handler
  Future<void> handleWebRedirectReturn(WidgetRef ref) async {
    if (kIsWeb) {
      try {
        debugPrint('Checking for web redirect result...');

        // Check if we're returning from a redirect
        final userCredential = await _auth.getRedirectResult();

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

  /// Signs the user out.
  ///
  /// The screen that triggered this (a bottom sheet, Settings, ...) is torn
  /// down as soon as auth state changes, so everything needing [ref] is
  /// grabbed first. The root MaterialApp swaps its `home` in place on sign-out,
  /// which leaves any route stacked above it on top of the login screen -- so
  /// those routes are popped up front. Nothing here waits on the network: it
  /// used to run a Firestore query before signing out (making logout fail
  /// offline) and awaited a slow, timeout-less HTTP call afterwards (leaving
  /// the sheet on screen for as long as the server took to answer).
  Future<void> signOut(WidgetRef ref) async {
    final pageController = ref.read(pageControllerProvider.notifier);
    final postNotifier = ref.read(postProvider.notifier);
    final currentUserId = _auth.currentUser?.uid;

    // Close bottom sheets, dialogs and pushed pages (Settings, ...) at once.
    RootKey.navigatorKey.currentState?.popUntil((route) => route.isFirst);

    try {
      if (currentUserId != null) {
        // Stop pushing to this device. Fire-and-forget with a cap: logout must
        // not depend on the notifications server being awake.
        unawaited(NotificationsServices.deleteFCMTokenFromServer(currentUserId)
            .timeout(const Duration(seconds: 15))
            .catchError(
                (Object e) => debugPrint('FCM token cleanup failed: $e')));

        // Keep only this user's own cached posts (local lookup, no network).
        await _dbHelper.cleanUpPosts(_dbHelper.cachedPostIdsForUser(currentUserId));
      }
      pageController.setPage(0);
      pageController.reset(); // Reset the PageController
      postNotifier.reset();
      _stopWatchingOwnDoc();
      clearCache();

      await _auth.signOut();
      resetAccountScopedProviders(ref);
      state = UserState();
    } catch (e) {
      state = state.copyWith(errorMessage: 'Error during logout: $e');
    }
  }

  /// Permanently deletes the signed-in account. Firebase requires a recent
  /// sign-in, so the caller passes the [password] for email accounts; Google
  /// accounts are re-authenticated through the Google flow instead. The
  /// `onUserDelete` Cloud Function then removes posts, photos, notifications
  /// and follower links. Throws [FirebaseAuthException] (e.g. `wrong-password`,
  /// `requires-recent-login`) so the dialog can show the reason.
  Future<void> deleteAccount(WidgetRef ref, {String? password}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final usesPassword =
        user.providerData.any((p) => p.providerId == 'password');
    if (usesPassword) {
      final email = user.email;
      if (email == null || password == null || password.isEmpty) {
        throw FirebaseAuthException(code: 'wrong-password');
      }
      await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password));
    } else if (kIsWeb) {
      await user.reauthenticateWithPopup(GoogleAuthProvider());
    } else {
      await user.reauthenticateWithProvider(GoogleAuthProvider());
    }

    final uid = user.uid;
    unawaited(NotificationsServices.deleteFCMTokenFromServer(uid)
        .timeout(const Duration(seconds: 10))
        .catchError((Object e) => debugPrint('FCM token cleanup failed: $e')));

    await user.delete();

    RootKey.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    try {
      await _dbHelper.cleanUpPosts(const <String>[]);
    } catch (e) {
      debugPrint('Local cache cleanup after delete failed: $e');
    }
    ref.read(pageControllerProvider.notifier)
      ..setPage(0)
      ..reset();
    ref.read(postProvider.notifier).reset();
    clearCache();
    resetAccountScopedProviders(ref);
    state = UserState();
  }

  Future<void> togglePrivacy(String uid) async {
    final userRef = _firestore.collection('users').doc(uid);
    await _firestore.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(userRef);
      if (snapshot.exists) {
        bool currentPrivacy = (snapshot.data() as Map<String, dynamic>?)?['isPrivate'] == true;
        bool newPrivacy = !currentPrivacy;
        transaction.update(userRef, {'isPrivate': newPrivacy});
      }
    });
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
