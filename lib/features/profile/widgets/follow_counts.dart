import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

import 'package:back_in_249/features/profile/pages/follow_preview.dart';

Widget buildFollowCounts(Map<String, dynamic> userDetails, BuildContext context) {
  final posts = (userDetails['posts'] as List?) ?? const [];
  final following = (userDetails['following'] as List?) ?? const [];
  final followers = (userDetails['followers'] as List?) ?? const [];
  final l10n = AppLocalizations.of(context)!;

  void open(String title, List ids) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            FollowersPage(title: title, userIds: List<String>.from(ids)),
      ),
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Stat(count: posts.length, label: l10n.posts),
        _Stat(
            count: following.length,
            label: l10n.following,
            onTap: () => open(l10n.following, following)),
        _Stat(
            count: followers.length,
            label: l10n.followers,
            onTap: () => open(l10n.followers, followers)),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.count, required this.label, this.onTap});
  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodyLarge?.color;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: color?.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}
