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

  /// Shown in the "Unfollow X?" confirmation.
  final String? displayName;
  const FollowButton(
      {super.key, required this.userId, this.idleLabel, this.displayName});

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool _busy = false;

  Future<void> _onPressed(
      {required bool isRequested, required bool isFollowing}) async {
    if (_busy) return;
    if (isFollowing &&
        !await confirmUnfollow(context, widget.displayName ?? '')) {
      return;
    }
    if (!mounted) return;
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
      // Visually compact, but the tap area still pads out to 48dp.
      tapTargetSize: MaterialTapTargetSize.padded,
      minimumSize: const WidgetStatePropertyAll(Size(92, 36)),
      padding:
          const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    );

    final child = _busy
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2))
        : Text(label, style: const TextStyle(fontSize: 14));

    void onTap() =>
        _onPressed(isRequested: isRequested, isFollowing: isFollowing);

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

/// Asks "Unfollow X?" before removing a follow. Returns true to proceed.
Future<bool> confirmUnfollow(BuildContext context, String name) async {
  final l = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(name.isEmpty ? l.unfollow : l.unfollowConfirmTitle(name)),
      content: Text(l.unfollowConfirmBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true), child: Text(l.unfollow)),
      ],
    ),
  );
  return ok == true;
}
