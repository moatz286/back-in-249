import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/utils/capitlize_name.dart';
import 'package:back_in_249/core/widgets/user_avatar.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';

/// One person's reaction on a post.
class Reactor {
  final String userId;
  final String emoji;
  const Reactor(this.userId, this.emoji);
}

/// Flattens a post's `{emoji: {'userIds': [...]}}` map into one row per
/// person, grouped by emoji in the order they appear.
List<Reactor> reactorsOf(Map<String, dynamic> emojis) {
  final out = <Reactor>[];
  final seen = <String>{};
  for (final e in emojis.entries) {
    final v = e.value;
    if (v is! Map) continue;
    for (final id in List<String>.from(v['userIds'] ?? const [])) {
      if (seen.add(id)) out.add(Reactor(id, e.key));
    }
  }
  return out;
}

/// Bottom sheet listing who reacted to a post (shown to the post's owner).
void showReactorsSheet(BuildContext context, Map<String, dynamic> emojis) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: _ReactorsList(reactors: reactorsOf(emojis)),
      ),
    ),
  );
}

class _ReactorsList extends StatefulWidget {
  final List<Reactor> reactors;
  const _ReactorsList({required this.reactors});

  @override
  State<_ReactorsList> createState() => _ReactorsListState();
}

class _ReactorsListState extends State<_ReactorsList> {
  final Map<String, Map<String, dynamic>> _profiles = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ids = widget.reactors.map((r) => r.userId).toList();
    try {
      for (var i = 0; i < ids.length; i += 10) {
        final chunk = ids.sublist(i, i + 10 > ids.length ? ids.length : i + 10);
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final d in snap.docs) {
          _profiles[d.id] = d.data();
        }
      }
    } catch (_) {
      // Show what we have; rows without a profile fall back to a plain label.
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
          child: Text(l.reactedBy(widget.reactors.length),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (widget.reactors.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l.noReactionsYet)),
          )
        else
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.reactors.length,
              itemBuilder: (context, i) {
                final r = widget.reactors[i];
                final p = _profiles[r.userId];
                final name = (p?['name'] as String?)?.trim() ?? '';
                final has = name.isNotEmpty;
                final shown = has ? capitalizeName(name) : l.unknownUser;
                return ListTile(
                  minVerticalPadding: 8,
                  leading: UserAvatar(
                    profilePicUrl: (p?['profilePicUrl'] as String?) ?? '',
                    name: shown,
                    radius: 22,
                  ),
                  title: Text(shown,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: has && ((p?['handler'] as String?) ?? '').isNotEmpty
                      ? Text('@${p!['handler']}',
                          maxLines: 1, overflow: TextOverflow.ellipsis)
                      : null,
                  trailing:
                      Text(r.emoji, style: const TextStyle(fontSize: 26)),
                  onTap: !has
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ProfilePage(userId: r.userId)));
                        },
                );
              },
            ),
          ),
      ],
    );
  }
}
