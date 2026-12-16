import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/feed/widgets/follow_suggestions_strip.dart';
import 'package:back_in_249/features/profile/providers/muted_users_provider.dart';
import 'package:back_in_249/features/profile/providers/user_relations_provider.dart';
import 'package:back_in_249/models/post_filter.dart';

/// Drops every provider whose state belongs to the signed-in account, so the
/// next person to sign in on this device never sees the previous one's
/// "Requested" buttons, dismissed suggestions, filters or muted accounts.
///
/// Add new per-account providers here (see CLAUDE.md "Rules of the road").
void resetAccountScopedProviders(WidgetRef ref) {
  ref.invalidate(pendingFollowRequestsProvider);
  ref.invalidate(feedSuggestionsProvider);
  ref.invalidate(dismissedSuggestionsProvider);
  ref.invalidate(mutedUsersProvider);
  ref.invalidate(feedFilterProvider);
  ref.invalidate(searchFilterProvider);
  ref.invalidate(userRelationsProvider);
}
