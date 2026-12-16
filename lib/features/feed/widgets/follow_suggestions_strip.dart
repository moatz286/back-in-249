import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';
import 'package:back_in_249/features/profile/pages/user_suggestions_page.dart';
import 'package:back_in_249/features/profile/providers/user_discovery_provider.dart';
import 'package:back_in_249/features/profile/widgets/follow_button.dart';
import 'package:back_in_249/models/user.dart';

class SuggestedPerson {
  final UserModel user;
  final bool followsYou;
  const SuggestedPerson(this.user, this.followsYou);
}

/// People who follow the signed-in user but aren't followed back come first
/// ("Follow back"), then friends-of-friends / popular accounts.
final feedSuggestionsProvider =
    FutureProvider<List<SuggestedPerson>>((ref) async {
  final me = FirebaseAuth.instance.currentUser?.uid;
  if (me == null) return [];

  final meDoc = await FirebaseFirestore.instance.collection('users').doc(me).get();
  final data = meDoc.data() ?? {};
  final following = List<String>.from(data['following'] ?? []);
  final followers = List<String>.from(data['followers'] ?? []);

  final result = <SuggestedPerson>[];
  final seen = <String>{me, ...following};

  // 1. Followers I don't follow back (capped to keep the read cheap).
  final followBackIds =
      followers.where((id) => !seen.contains(id)).take(10).toList();
  if (followBackIds.isNotEmpty) {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: followBackIds)
        .get();
    for (final doc in snap.docs) {
      final map = doc.data();
      map['id'] ??= doc.id;
      result.add(SuggestedPerson(UserModel.fromMap(map), true));
      seen.add(doc.id);
    }
  }

  // 2. Suggestions (friends of friends, then others).
  try {
    final suggestions =
        await ref.read(userDiscoveryProvider.notifier).getSuggestions();
    for (final u in suggestions) {
      if (seen.add(u.id)) result.add(SuggestedPerson(u, false));
    }
  } catch (_) {}

  return result.take(15).toList();
});

final dismissedSuggestionsProvider =
    StateProvider<Set<String>>((ref) => <String>{});

/// Instagram-style horizontal carousel shown inside the feed.
class FollowSuggestionsStrip extends ConsumerWidget {
  const FollowSuggestionsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final async = ref.watch(feedSuggestionsProvider);
    final dismissed = ref.watch(dismissedSuggestionsProvider);

    final people = (async.value ?? const <SuggestedPerson>[])
        .where((p) => !dismissed.contains(p.user.id))
        .toList();
    if (people.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      local.peopleYouMayKnow,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UserSuggestionsPage(
                          onComplete: () =>
                              ref.invalidate(feedSuggestionsProvider),
                          isComplete: true,
                        ),
                      ),
                    ),
                    child: Text(local.seeAll),
                  ),
                ],
              ),
            ),
            SizedBox(
              // Grows with the user's font size so large text doesn't overflow.
              height: 218 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: people.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) => _PersonCard(
                  person: people[i],
                  onDismiss: () => ref
                      .read(dismissedSuggestionsProvider.notifier)
                      .update((s) => {...s, people[i].user.id}),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final SuggestedPerson person;
  final VoidCallback onDismiss;
  const _PersonCard({required this.person, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final u = person.user;

    return SizedBox(
      width: 150,
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: theme.dividerColor),
        ),
        child: Stack(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ProfilePage(key: ValueKey(u.id), userId: u.id),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        UserAvatar(
                          profilePicUrl: u.profilePicUrl,
                          name: u.name,
                          radius: 32,
                          backgroundColor: theme.primaryColor,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          u.name.isNotEmpty ? u.name : '@${u.handler}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '@${u.handler}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          person.followsYou
                              ? local.followsYou
                              : local.suggestedForYou,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.primaryColor,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FollowButton(
                        userId: u.id,
                        displayName: u.name,
                        idleLabel:
                            person.followsYou ? local.followBack : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: IconButton(
                tooltip: AppLocalizations.of(context)!.a11yClose,
                iconSize: 18,
                icon: const Icon(Icons.close),
                onPressed: onDismiss,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
