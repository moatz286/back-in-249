import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/post_filter.dart';

PostModel _post(String id, String location, DateTime at,
        {double? lat, double? lng}) =>
    PostModel(
      id: id,
      userId: 'u',
      timestamp: at,
      image: const ['x'],
      location: location,
      caption: '',
      emojis: const {},
      totalReactions: 0,
      name: '',
      handler: '',
      profilePicUrl: '',
      bio: '',
      latitude: lat,
      longitude: lng,
    );

void main() {
  final posts = [
    _post('1', 'Khartoum', DateTime(2026, 1, 10)),
    _post('2', 'Omdurman', DateTime(2026, 3, 5)),
    _post('3', '', DateTime(2026, 3, 20)),
  ];

  test('empty filter keeps everything', () {
    expect(const PostFilter().apply(posts), posts);
    expect(const PostFilter().isActive, isFalse);
  });

  test('location matches case-insensitively as a substring', () {
    final r = const PostFilter(location: 'khar').apply(posts);
    expect(r.map((p) => p.id), ['1']);
  });

  test('date range is inclusive of both end days', () {
    final f = PostFilter(
        range: DateTimeRange(
            start: DateTime(2026, 3, 5), end: DateTime(2026, 3, 20)));
    expect(f.apply(posts).map((p) => p.id), ['2', '3']);
  });

  test('location and date combine', () {
    final f = PostFilter(
        location: 'omd',
        range: DateTimeRange(
            start: DateTime(2026, 1, 1), end: DateTime(2026, 1, 31)));
    expect(f.apply(posts), isEmpty);
  });

  test('coordinates round-trip through toMap/fromMap and are optional', () {
    final pinned = _post('4', 'Port Sudan', DateTime(2026, 2, 1),
        lat: 19.6158, lng: 37.2164);
    final back = PostModel.fromMap(pinned.toMap());
    expect(back.hasCoordinates, isTrue);
    expect(back.latitude, 19.6158);
    final plain = _post('5', 'x', DateTime(2026, 2, 1));
    expect(plain.toMap().containsKey('latitude'), isFalse);
    expect(PostModel.fromMap(plain.toMap()).hasCoordinates, isFalse);
  });
}
