import 'package:back_in_249/features/feed/widgets/reactors_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reactorsOf lists each person once, grouped by emoji', () {
    final r = reactorsOf({
      '❤️': {'userIds': ['a', 'b']},
      '😂': {'userIds': ['c', 'a']}, // a changed mind: still listed once
      '👍': {'userIds': []},
    });
    expect(r.map((x) => '${x.userId}${x.emoji}'), ['a❤️', 'b❤️', 'c😂']);
  });

  test('reactorsOf copes with empty or odd data', () {
    expect(reactorsOf({}), isEmpty);
    expect(reactorsOf({'❤️': 'oops'}), isEmpty);
  });
}
