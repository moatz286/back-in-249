import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accounts whose posts are hidden from the feed without blocking them (they
/// can still follow you and see your posts). Kept on this device, separately
/// for each signed-in account.
class MutedUsersNotifier extends StateNotifier<Set<String>> {
  final String _key;

  MutedUsersNotifier(String? uid)
      : _key = uid == null ? 'muted_users' : 'muted_users_$uid',
        super(<String>{}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = (prefs.getStringList(_key) ?? const <String>[]).toSet();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state.toList());
  }

  Future<void> mute(String userId) async {
    state = {...state, userId};
    await _save();
  }

  Future<void> unmute(String userId) async {
    state = {...state}..remove(userId);
    await _save();
  }
}

final mutedUsersProvider =
    StateNotifierProvider<MutedUsersNotifier, Set<String>>(
        (ref) => MutedUsersNotifier(FirebaseAuth.instance.currentUser?.uid));
