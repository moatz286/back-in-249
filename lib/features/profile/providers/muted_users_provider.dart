import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accounts whose posts are hidden from the feed without blocking them (they
/// can still follow you and see your posts). Kept on this device.
class MutedUsersNotifier extends StateNotifier<Set<String>> {
  static const _key = 'muted_users';

  MutedUsersNotifier() : super(<String>{}) {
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
        (ref) => MutedUsersNotifier());
