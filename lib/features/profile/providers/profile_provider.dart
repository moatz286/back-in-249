import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/data/repositories/user_repository.dart';

class ProfileState {
  final Map<String, dynamic>? userDetails;
  final List<Map<String, dynamic>> userPosts;
  final List<Map<String, dynamic>> followRequests;
  final List<Map<String, dynamic>> blockedUsers;
  final String? errorMessage;
  final bool hasSentRequest;
  final bool isLoading;
  final bool hasError;
  final bool isBlockedByCurrentUser;
  final bool isBlockedByProfileUser;

  ProfileState({
    this.userDetails,
    required this.userPosts,
    required this.followRequests,
    required this.blockedUsers,
    this.errorMessage,
    this.hasSentRequest = false,
    this.isLoading = true,
    this.hasError = false,
    this.isBlockedByCurrentUser = false,
    this.isBlockedByProfileUser = false,
  });

  ProfileState copyWith({
    Map<String, dynamic>? userDetails,
    List<Map<String, dynamic>>? userPosts,
    List<Map<String, dynamic>>? followRequests,
    List<Map<String, dynamic>>? blockedUsers,
    String? errorMessage,
    bool? hasSentRequest,
    bool? isLoading,
    bool? hasError,
    bool? isBlockedByCurrentUser,
    bool? isBlockedByProfileUser,
  }) {
    return ProfileState(
      userDetails: userDetails ?? this.userDetails,
      userPosts: userPosts ?? this.userPosts,
      followRequests: followRequests ?? this.followRequests,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      errorMessage: errorMessage ?? this.errorMessage,
      hasSentRequest: hasSentRequest ?? this.hasSentRequest,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      isBlockedByCurrentUser:
          isBlockedByCurrentUser ?? this.isBlockedByCurrentUser,
      isBlockedByProfileUser:
          isBlockedByProfileUser ?? this.isBlockedByProfileUser,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  FirebaseFirestore? _firestoreOverride;
  FirebaseAuth? _authOverride;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  UserRepository? _userRepoOverride;
  UserRepository get _userRepo =>
      _userRepoOverride ??= UserRepository(firestore: _firestoreOverride);
  final String userId;

  StreamSubscription? _userSubscription;
  StreamSubscription? _postsSubscription;
  StreamSubscription? _blockedUsersSubscription;
  StreamSubscription? _requestsSubscription;
  StreamSubscription? _currentUserBlockedSubscription;
  StreamSubscription? _profileUserBlockedSubscription;

  bool _isDisposed = false;

  ProfileNotifier(this.userId,
      {FirebaseFirestore? firestore, FirebaseAuth? auth, UserRepository? userRepository})
      : _firestoreOverride = firestore,
        _authOverride = auth,
        _userRepoOverride = userRepository,
        super(ProfileState(
          userPosts: [],
          followRequests: [],
          blockedUsers: [],
          userDetails: null,
          errorMessage: '',
          hasSentRequest: false,
          isLoading: true,
          hasError: false,
          isBlockedByCurrentUser: false,
          isBlockedByProfileUser: false,
        )) {
    _initProfileData();
  }

  Future<void> _initProfileData() async {
    if (_isDisposed) return;

    try {
      state = state.copyWith(isLoading: true, hasError: false);
      await _setupUserListener();
      await _setupPostsListener();
      await _setupBlockStatusListeners();

      await _setupFollowRequestsListener();
      if (userId == _auth.currentUser?.uid) {
        await _setupBlockedUsersListener();
      }
    } catch (error) {
      if (_isDisposed) return;
      state = state.copyWith(
          hasError: true,
          isLoading: false,
          errorMessage: 'Failed to initialize profile: $error');
    }
  }

  Future<void> _setupUserListener() async {
    await _userSubscription?.cancel();
    if (_isDisposed) return;

    _userSubscription = _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .handleError((error) {
      if (_isDisposed) return;
      state = state.copyWith(
          hasError: true,
          isLoading: false,
          errorMessage: 'Failed to load user: $error');
    }).listen((snapshot) {
      if (_isDisposed) return;

      if (!snapshot.exists) {
        state = state.copyWith(
            hasError: true, isLoading: false, errorMessage: 'User not found');
        return;
      }

      final data = snapshot.data() ?? {};

      state = state.copyWith(
        userDetails: {
          'posts': data['posts'] ?? [],
          'profilePicUrl': data['profilePicUrl'],
          'following': data['following'] ?? [],
          'followers': data['followers'] ?? [],
          'name': data['name'] ?? 'Unknown',
          'handler': data['handler'] ?? 'unknown',
          'isPrivate': data['isPrivate'] ?? false,
          'bio': data['bio'] ?? '',
        },
        isLoading: false,
        hasError: false,
      );
    });
  }

  Future<void> _setupPostsListener() async {
    await _postsSubscription?.cancel();
    if (_isDisposed) return;

    _postsSubscription = _firestore
        .collection('posts')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .handleError((error) {
      if (_isDisposed) return;
      state = state.copyWith(
          hasError: true, errorMessage: 'Failed to load posts: $error');
    }).listen((snapshot) {
      if (_isDisposed) return;

      final userPosts = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        return {
          'id': doc.id,
          'userId': data['userId'] ?? '',
          'image': data['image'] ?? '',
          'location': data['location'] ?? '',
          'caption': data['caption'] ?? '',
          'totalReactions': data['totalReactions'] ?? 0,
          'timestamp': data['timestamp'] is Timestamp
              ? (data['timestamp'] as Timestamp).toDate()
              : null,
          'emojis': data['emojis'] ?? [],
          'name': data['name'] ?? '',
          'handler': data['handler'] ?? '',
          'profilePicUrl': data['profilePicUrl'] ?? '',
          'bio': data['bio'] ?? '',
        };
      }).toList();

      state = state.copyWith(userPosts: userPosts);
    });
  }

  Future<void> _setupBlockStatusListeners() async {
    await _currentUserBlockedSubscription?.cancel();
    await _profileUserBlockedSubscription?.cancel();
    if (_isDisposed) return;

    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;

    try {
      // Listen if current user has blocked the profile user
      _currentUserBlockedSubscription = _firestore
          .collection('users')
          .doc(currentUserId)
          .collection('blocked_users')
          .doc(userId)
          .snapshots()
          .handleError((error) {
        if (_isDisposed) return;
        if (error.toString().contains('PERMISSION_DENIED')) {
          state = state.copyWith(isBlockedByCurrentUser: false);
        }
      }).listen((snapshot) {
        if (_isDisposed) return;
        state = state.copyWith(isBlockedByCurrentUser: snapshot.exists);
      });

      // Listen if profile user has blocked the current user
      _profileUserBlockedSubscription = _firestore
          .collection('users')
          .doc(userId)
          .collection('blocked_users')
          .doc(currentUserId)
          .snapshots()
          .handleError((error) {
        if (_isDisposed) return;
        if (error.toString().contains('PERMISSION_DENIED')) {
          state = state.copyWith(isBlockedByProfileUser: false);
        }
      }).listen((snapshot) {
        if (_isDisposed) return;
        state = state.copyWith(isBlockedByProfileUser: snapshot.exists);
      });
    } catch (error) {
      if (_isDisposed) return;
      state = state.copyWith(hasError: true, errorMessage: error.toString());
    }
  }

  Future<void> _setupFollowRequestsListener() async {
    await _requestsSubscription?.cancel();
    if (_isDisposed) return;

    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) return;

    final collection =
        _firestore.collection('users').doc(userId).collection('follow_requests');

    // Someone else's profile: we may only read the requests WE sent, which is
    // what tells us whether "Requested" is still true (the owner may have
    // rejected it, or it may have been accepted).
    if (currentUserId != userId) {
      _requestsSubscription = collection
          .where('followerId', isEqualTo: currentUserId)
          .snapshots()
          .handleError((error) {
        // Older rules: keep whatever the optimistic flag says.
      }).listen((snapshot) {
        if (_isDisposed) return;
        state = state.copyWith(
            hasSentRequest: snapshot.docs.any(
                (d) => (d.data()['status'] ?? 'pending') == 'pending'));
      });
      return;
    }

    _requestsSubscription = collection
        .orderBy('timestamp', descending: true)
        .snapshots()
        .handleError((error) {
      if (_isDisposed) return;
      if (error.toString().contains('PERMISSION_DENIED')) {
        state = state.copyWith(followRequests: []);
      }
    }).listen((snapshot) {
      if (_isDisposed) return;

      final followRequests = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'followerId': data['followerId'],
          'timestamp': data['timestamp'] != null ? (data['timestamp'] as Timestamp).toDate() : DateTime.now(),
          'status': data['status'] ?? 'pending',
        };
      }).toList();

      state = state.copyWith(followRequests: followRequests);
    });
  }

  Future<void> _setupBlockedUsersListener() async {
    await _blockedUsersSubscription?.cancel();
    if (_isDisposed) return;

    _blockedUsersSubscription = _firestore
        .collection('users')
        .doc(userId)
        .collection('blocked_users')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .handleError((error) {
      if (_isDisposed) return;
      if (error.toString().contains('PERMISSION_DENIED')) {
        state = state.copyWith(blockedUsers: []);
      }
    }).listen((snapshot) {
      if (_isDisposed) return;

      final blockedUsers = snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'blockedUserId': doc.id,
          'timestamp': doc['timestamp'] != null ? (doc['timestamp'] as Timestamp).toDate() : DateTime.now(),
        };
      }).toList();

      state = state.copyWith(blockedUsers: blockedUsers);
    });
  }

  Future<void> refreshProfile() async {
    if (_isDisposed) return;

    state = state.copyWith(isLoading: true);
    await _cancelAllSubscriptions();
    await _initProfileData();
  }

  Future<void> _cancelAllSubscriptions() async {
    await _userSubscription?.cancel();
    await _postsSubscription?.cancel();
    await _blockedUsersSubscription?.cancel();
    await _requestsSubscription?.cancel();
    await _currentUserBlockedSubscription?.cancel();
    await _profileUserBlockedSubscription?.cancel();

    _userSubscription = null;
    _postsSubscription = null;
    _blockedUsersSubscription = null;
    _requestsSubscription = null;
    _currentUserBlockedSubscription = null;
    _profileUserBlockedSubscription = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelAllSubscriptions().ignore();
    super.dispose();
  }

  // Rest of your methods (checkBlockStatus, canInteract, sendFollowRequest) remain the same
  Future<Map<String, bool>> checkBlockStatus() async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) {
      return {'isBlockedByCurrentUser': false, 'isBlockedByProfileUser': false};
    }

    try {
      final isBlockedByCurrentUser =
          await _userRepo.isBlockedBy(currentUserId, userId);
      final isBlockedByProfileUser =
          await _userRepo.isBlockedBy(userId, currentUserId);

      return {
        'isBlockedByCurrentUser': isBlockedByCurrentUser,
        'isBlockedByProfileUser': isBlockedByProfileUser,
      };
    } catch (error) {
      if (error.toString().contains('PERMISSION_DENIED')) {
        return {
          'isBlockedByCurrentUser': false,
          'isBlockedByProfileUser': false
        };
      }
      if (!_isDisposed) {
        state = state.copyWith(hasError: true, errorMessage: error.toString());
      }
      return {'isBlockedByCurrentUser': false, 'isBlockedByProfileUser': false};
    }
  }

  bool canInteract() {
    return !state.isBlockedByCurrentUser && !state.isBlockedByProfileUser;
  }

  /// Optimistically flips the button to "Requested" right after a follow
  /// request is sent. The `follow_requests` stream above lives under
  /// `users/{profileUserId}/follow_requests`, which only the profile owner
  /// can read -- the requester's own listener gets PERMISSION_DENIED and
  /// silently resets to an empty list (see the handleError above), so
  /// without this the button never updates on the requester's device even
  /// though the request was created successfully.
  void markRequestSent() {
    if (_isDisposed) return;
    state = state.copyWith(hasSentRequest: true);
  }

  /// Reverts the optimistic "Requested" flag when the requester cancels
  /// their own pending request.
  void clearSentRequest() {
    if (_isDisposed) return;
    state = state.copyWith(hasSentRequest: false);
  }

  Future<void> sendFollowRequest(
      String targetUserId, String currentUserId) async {
    if (_isDisposed) return;

    try {
      final blockStatus = await checkBlockStatus();
      if (blockStatus['isBlockedByCurrentUser'] == true ||
          blockStatus['isBlockedByProfileUser'] == true) {
        throw Exception(
            'Cannot send follow request - blocked relationship exists');
      }

      await _firestore
          .collection('users')
          .doc(targetUserId)
          .collection('follow_requests')
          .add({
        'uid': targetUserId,
        'followerId': currentUserId,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await Future.delayed(const Duration(seconds: 1));
      await refreshProfile();
    } catch (error) {
      throw Exception('Failed to send follow request: $error');
    }
  }
}

final profileProvider = StateNotifierProvider.autoDispose
    .family<ProfileNotifier, ProfileState, String>(
  (ref, userId) => ProfileNotifier(userId),
);
