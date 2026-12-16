import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/widgets/empty_state.dart';
import 'package:back_in_249/core/widgets/error_state.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';
import 'package:back_in_249/data/repositories/user_repository.dart';
import 'package:back_in_249/features/profile/providers/muted_users_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';

class _BlockedUser {
  final String id;
  final String name;
  final String handler;
  final String? picUrl;
  const _BlockedUser(this.id, this.name, this.handler, this.picUrl);
}

/// Lists everyone the signed-in user has blocked, with a one-tap Unblock.
class BlockedAccountsPage extends ConsumerStatefulWidget {
  /// Shows muted accounts (hidden from the feed) instead of blocked ones.
  final bool muted;
  const BlockedAccountsPage({super.key, this.muted = false});

  @override
  ConsumerState<BlockedAccountsPage> createState() =>
      _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends ConsumerState<BlockedAccountsPage> {
  List<_BlockedUser> _users = [];
  bool _loading = true;
  bool _failed = false;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final me = FirebaseAuth.instance.currentUser?.uid;
      if (me == null) {
        setState(() => _loading = false);
        return;
      }
      final ids = widget.muted
          ? ref.read(mutedUsersProvider).toList()
          : await UserRepository().getBlockedUserIds(me);
      final firestore = FirebaseFirestore.instance;
      final users = await Future.wait(ids.map((id) async {
        try {
          final doc = await firestore.collection('users').doc(id).get();
          final d = doc.data() ?? {};
          return _BlockedUser(id, (d['name'] ?? '') as String,
              (d['handler'] ?? '') as String, d['profilePicUrl'] as String?);
        } catch (_) {
          return _BlockedUser(id, '', '', null);
        }
      }));
      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _unblock(_BlockedUser user) async {
    final local = AppLocalizations.of(context);
    setState(() => _busy.add(user.id));
    if (widget.muted) {
      await ref.read(mutedUsersProvider.notifier).unmute(user.id);
    } else {
      await ref.read(userRelationsProvider.notifier).unblockUser(user.id);
    }
    if (!mounted) return;
    setState(() {
      _busy.remove(user.id);
      _users = _users.where((u) => u.id != user.id).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(widget.muted
              ? (local?.unmute ?? 'Unmute')
              : (local?.user_unblocked ?? 'User unblocked'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator.adaptive());
    } else if (_failed) {
      body = ErrorStateWidget(
        message: local?.noInternetSignIn ?? 'Something went wrong',
        onRetry: _load,
        retryLabel: local?.retry ?? 'Retry',
      );
    } else if (_users.isEmpty) {
      body = EmptyStateWidget(
        icon: widget.muted ? Icons.volume_off_outlined : Icons.block_outlined,
        title: widget.muted
            ? (local?.noMutedAccounts ?? "You haven't muted anyone.")
            : (local?.noBlockedAccounts ?? "You haven't blocked anyone."),
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _users.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final u = _users[i];
          final busy = _busy.contains(u.id);
          return ListTile(
            leading: UserAvatar(
              profilePicUrl: u.picUrl,
              name: u.name,
              backgroundColor: theme.primaryColor,
            ),
            title: Text(u.name.isNotEmpty ? u.name : u.id,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: u.handler.isNotEmpty ? Text('@${u.handler}') : null,
            trailing: OutlinedButton(
              onPressed: busy ? null : () => _unblock(u),
              child: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(widget.muted
                      ? (local?.unmute ?? 'Unmute')
                      : (local?.label_unblock ?? 'Unblock')),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.muted
            ? (local?.mutedAccounts ?? 'Muted accounts')
            : (local?.blockedAccounts ?? 'Blocked accounts')),
      ),
      body: SafeArea(child: body),
    );
  }
}
