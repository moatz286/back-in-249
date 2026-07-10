import 'package:flutter_test/flutter_test.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/user.dart';

void main() {
  group('PostModel', () {
    test('fromMap round-trips through toMap', () {
      final original = PostModel(
        id: 'p1',
        userId: 'u1',
        timestamp: DateTime(2024, 1, 15),
        image: ['https://example.com/img.jpg'],
        location: 'Khartoum',
        caption: 'Hello Sudan',
        emojis: {'❤️': 3},
        totalReactions: 3,
        name: 'Test User',
        handler: 'testuser',
        profilePicUrl: '',
        bio: '',
      );

      final map = original.toMap();
      final restored = PostModel.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.userId, original.userId);
      expect(restored.caption, original.caption);
      expect(restored.location, original.location);
      expect(restored.image, original.image);
      expect(restored.totalReactions, original.totalReactions);
    });

    test('copyWith only changes specified fields', () {
      final post = PostModel(
        id: 'p1',
        userId: 'u1',
        timestamp: DateTime(2024, 1, 15),
        image: ['https://example.com/img.jpg'],
        location: 'Khartoum',
        caption: 'Original',
        emojis: {},
        totalReactions: 0,
        name: 'User',
        handler: 'user',
        profilePicUrl: '',
        bio: '',
      );

      final updated = post.copyWith(caption: 'Updated');
      expect(updated.caption, 'Updated');
      expect(updated.id, post.id);
      expect(updated.location, post.location);
    });
  });

  group('UserModel', () {
    test('fromMap restores all fields', () {
      final map = {
        'id': 'u1',
        'name': 'Mutaz',
        'handler': 'mutaz',
        'email': 'mutaz@example.com',
        'bio': 'Test bio',
        'profilePicUrl': '',
        'following': ['u2'],
        'followers': [],
        'posts': [],
        'bookmarks': [],
        'isPrivate': false,
      };

      final user = UserModel.fromMap(map);
      expect(user.id, 'u1');
      expect(user.name, 'Mutaz');
      expect(user.handler, 'mutaz');
      expect(user.following, ['u2']);
      expect(user.isPrivate, false);
    });
  });
}
