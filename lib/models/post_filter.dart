import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:back_in_249/models/post.dart';

/// Location + date-range filter applied client-side to already-loaded posts.
/// Location is a case-insensitive "contains" match on the post's free-text
/// location, so it works for every existing post.
class PostFilter {
  final String location;
  final DateTimeRange? range;

  const PostFilter({this.location = '', this.range});

  bool get isActive => location.trim().isNotEmpty || range != null;

  PostFilter copyWith(
          {String? location, DateTimeRange? range, bool clearRange = false}) =>
      PostFilter(
        location: location ?? this.location,
        range: clearRange ? null : (range ?? this.range),
      );

  bool matches(PostModel p) {
    final q = location.trim().toLowerCase();
    if (q.isNotEmpty && !p.location.toLowerCase().contains(q)) return false;
    final r = range;
    if (r != null) {
      final start = DateTime(r.start.year, r.start.month, r.start.day);
      final end = DateTime(r.end.year, r.end.month, r.end.day)
          .add(const Duration(days: 1));
      final when = p.displayDate; // the photo's own date when known
      if (when.isBefore(start) || !when.isBefore(end)) {
        return false;
      }
    }
    return true;
  }

  List<PostModel> apply(List<PostModel> posts) =>
      isActive ? posts.where(matches).toList() : posts;
}

final feedFilterProvider = StateProvider<PostFilter>((_) => const PostFilter());
final searchFilterProvider =
    StateProvider<PostFilter>((_) => const PostFilter());
