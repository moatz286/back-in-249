import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/models/user.dart';

class UserDiscoveryState {
  final List<UserModel> searchResults;
  final bool isLoading;
  final String errorMessage;

  UserDiscoveryState({
    this.searchResults = const [],
    this.isLoading = false,
    this.errorMessage = '',
  });

  UserDiscoveryState copyWith({
    List<UserModel>? searchResults,
    bool? isLoading,
    String? errorMessage,
  }) {
    return UserDiscoveryState(
      searchResults: searchResults ?? this.searchResults,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// User search and "who to follow" suggestions -- split out of the old
// UserNotifier god-class, which mixed these in with auth and follow/block.
// Auth + own-identity stays in features/auth/providers/user_provider.dart;
// follow/block/report moved to user_relations_provider.dart.
class UserDiscoveryNotifier extends StateNotifier<UserDiscoveryState> {
  FirebaseAuth? _authOverride;
  FirebaseFirestore? _firestoreOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;

  final Map<String, List<UserModel>> _searchCache = {};

  UserDiscoveryNotifier({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore,
        super(UserDiscoveryState());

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
            isLoading: false);
        return;
      }

      // Convert query to lowercase for case-insensitive search
      final searchTerm = query.toLowerCase();

      // Search by the normalized lowercase name (written on signup/edit).
      final nameLowerQuery = _firestore
          .collection('users')
          .where('nameLower', isGreaterThanOrEqualTo: searchTerm)
          .where('nameLower', isLessThan: '${searchTerm}z')
          .limit(10);

      // Fallback for older docs written before `nameLower` existed: this only
      // matches when the stored casing happens to equal the typed casing.
      final nameQuery = _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: searchTerm)
          .where('name', isLessThan: '${searchTerm}z')
          .limit(10);

      // Search by handler (already stored lowercase at write time).
      final handlerQuery = _firestore
          .collection('users')
          .where('handler', isGreaterThanOrEqualTo: searchTerm)
          .where('handler', isLessThan: '${searchTerm}z')
          .limit(10);

      // Execute all queries in parallel
      final [nameLowerResults, nameResults, handlerResults] =
          await Future.wait([
        nameLowerQuery.get(),
        nameQuery.get(),
        handlerQuery.get(),
      ]);

      // Combine and deduplicate results
      final allDocs = [
        ...nameLowerResults.docs,
        ...nameResults.docs,
        ...handlerResults.docs,
      ];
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
}

final userDiscoveryProvider =
    StateNotifierProvider<UserDiscoveryNotifier, UserDiscoveryState>((ref) {
  return UserDiscoveryNotifier();
});
