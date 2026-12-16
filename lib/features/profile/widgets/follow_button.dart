import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';

/// Compact Follow / Requested / Following button for list rows (search
/// results). Hidden for the signed-in user's own row.
class FollowButton extends ConsumerStatefulWidget {
  final String userId;

  /// Label for the not-yet-following state (e.g. "Follow back").
  final String? idleLabel;
  const FollowButton({super.key, required this.userId, this.idleLabel});

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool _busy = false;

  Future<void> _onPressed({required bool isRequested}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final relations = ref.read(userRelationsProvider.notifier);
    try {
      if (isRequested) {
        await relations.cancelFollowRequest(widget.userId);
      } else {
        // toggleFollow unfollows when already following, follows (or sends a
        // request for a private account) otherwise.
        await relations.toggleFollow(widget.userId);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser?.uid;
    if (me == null || me == widget.userId) return const SizedBox.shrink();

    final local = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final following =
        ref.watch(userProvider.select((s) => s.userModel?.following)) ??
            const <String>[];
    final isFollowing = following.contains(widget.userId);
    final isRequested =
        ref.watch(pendingFollowRequestsProvider).contains(widget.userId);

    final label = isFollowing
        ? (local?.following ?? 'Following')
        : isRequested
            ? (local?.requested ?? 'Requested')
            : (widget.idleLabel ?? local?.follow ?? 'Follow');

    final style = ButtonStyle(
      visualDensity: VisualDensity.compact,
      minimumSize: const WidgetStatePropertyAll(Size(92, 34)),
      padding:
          const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    );

    final child = _busy
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2))
        : Text(label, style: const TextStyle(fontSize: 13));

    void onTap() => _onPressed(isRequested: isRequested);

    if (isFollowing || isRequested) {
      return OutlinedButton(
        style: style.copyWith(
          foregroundColor: WidgetStatePropertyAll(theme.colorScheme.primary),
        ),
        onPressed: _busy ? null : onTap,
        child: child,
      );
    }
    return FilledButton(
      style: style,
      onPressed: _busy ? null : onTap,
      child: child,
    );
  }
}
