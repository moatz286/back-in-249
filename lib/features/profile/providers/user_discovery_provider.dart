import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/features/profile/services/suggestion_ranking.dart';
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

      final meDoc = await _firestore.collection('users').doc(currentUserId).get();
      final following = List<String>.from(meDoc.data()?['following'] ?? const [])
          .toSet();
      final excluded = await _blockedIds(currentUserId);

      final suggestions = (await _randomUsers(40))
          .where((u) => isSuggestable(u,
              me: currentUserId, following: following, excluded: excluded))
          .take(20)
          .toList();
      return suggestions;
    } catch (e) {
      debugPrint('Error in getSignupSuggestions: $e');
      return [];
    }
  }

  /// Accounts I must never be offered: people I blocked.
  Future<Set<String>> _blockedIds(String me) async {
    try {
      final snap = await _firestore
          .collection('users')
          .doc(me)
          .collection('blocked_users')
          .limit(500)
          .get();
      return snap.docs.map((d) => d.id).toSet();
    } catch (_) {
      return {};
    }
  }

  /// Up to [count] users starting at a random point in the id order, so the
  /// "discover" fallback isn't the same few accounts for everybody.
  Future<List<UserModel>> _randomUsers(int count) async {
    final start = FirebaseFirestore.instance.collection('users').doc().id;
    final snap = await _firestore
        .collection('users')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: start)
        .limit(count)
        .get();
    var docs = snap.docs;
    if (docs.length < count) {
      // Wrapped past the end: top up from the beginning.
      final more = await _firestore
          .collection('users')
          .where(FieldPath.documentId, isLessThan: start)
          .limit(count - docs.length)
          .get();
      docs = [...docs, ...more.docs];
    }
    return docs.map((d) {
      final map = d.data();
      map['id'] ??= d.id;
      return UserModel.fromMap(map);
    }).toList();
  }

  Future<List<UserModel>> getSmartSuggestions() async {
    try {
      final me = _auth.currentUser?.uid;
      if (me == null) return [];

      final meDoc = await _firestore.collection('users').doc(me).get();
      if (!meDoc.exists) return await getSignupSuggestions();

      final following =
          List<String>.from(meDoc.data()?['following'] ?? const []);
      final followers =
          List<String>.from(meDoc.data()?['followers'] ?? const []);
      if (following.isEmpty) return await getSignupSuggestions();

      final followingSet = following.toSet();
      final followersSet = followers.toSet();
      final excluded = await _blockedIds(me);

      // Look at a random sample of up to 30 accounts I follow (not just the
      // first 10) and count how often each other account shows up around them.
      final sample = (following.toList()..shuffle()).take(30).toList();
      final byFollowers = <String, int>{}; // follows one of my follows
      final byFollowing = <String, int>{}; // followed by one of my follows
      final pool = <String, UserModel>{};

      for (var i = 0; i < sample.length; i += 10) {
        final chunk = sample.sublist(i, min(i + 10, sample.length));
        final docs = await _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final d in docs.docs) {
          final data = d.data();
          for (final id in List<String>.from(data['followers'] ?? const [])) {
            byFollowers[id] = (byFollowers[id] ?? 0) + 1;
          }
          for (final id in List<String>.from(data['following'] ?? const [])) {
            byFollowing[id] = (byFollowing[id] ?? 0) + 1;
          }
        }
      }

      // Candidate ids: friends of friends, plus people who follow me.
      final ids = <String>{...byFollowers.keys, ...byFollowing.keys, ...followersSet}
        ..removeWhere((id) =>
            id == me || followingSet.contains(id) || excluded.contains(id));

      // Fetch the strongest candidates first (cap the reads).
      final ordered = ids.toList()
        ..sort((a, b) {
          final sa = (byFollowing[a] ?? 0) * 2 + (byFollowers[a] ?? 0);
          final sb = (byFollowing[b] ?? 0) * 2 + (byFollowers[b] ?? 0);
          return sb.compareTo(sa);
        });
      final toFetch = ordered.take(60).toList();
      for (var i = 0; i < toFetch.length; i += 10) {
        final chunk = toFetch.sublist(i, min(i + 10, toFetch.length));
        final docs = await _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final d in docs.docs) {
          final map = d.data();
          map['id'] ??= d.id;
          pool[d.id] = UserModel.fromMap(map);
        }
      }

      final candidates = [
        for (final u in pool.values)
          if (isSuggestable(u,
              me: me, following: followingSet, excluded: excluded))
            SuggestionCandidate(
              u,
              followedByMyFollowing: byFollowing[u.id] ?? 0,
              followsMyFollowing: byFollowers[u.id] ?? 0,
              followsMe: followersSet.contains(u.id),
            ),
      ];

      final ranked = rankSuggestions(candidates, limit: 10);

      // Not enough people around me: fill with random accounts.
      if (ranked.length < 10) {
        final have = ranked.map((u) => u.id).toSet();
        final extra = await _randomUsers(30);
        for (final u in extra) {
          if (ranked.length >= 10) break;
          if (!have.contains(u.id) &&
              isSuggestable(u,
                  me: me, following: followingSet, excluded: excluded)) {
            ranked.add(u);
            have.add(u.id);
          }
        }
      }
      return ranked;
    } catch (e) {
      debugPrint('Error in getSmartSuggestions: $e');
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
