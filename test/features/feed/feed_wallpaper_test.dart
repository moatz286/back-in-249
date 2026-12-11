import 'package:back_in_249/features/feed/widgets/feed_wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final isDark in [false, true]) {
    testWidgets('wallpaper lays out and follows scrolling (dark: $isDark)',
        (tester) async {
      final offset = ValueNotifier<double>(0);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FeedWallpaper(
            isDark: isDark,
            scrollOffset: offset,
            child: ListView(
              children: List.generate(
                  30, (i) => SizedBox(height: 200, child: Text('post $i'))),
            ),
          ),
        ),
      ));
      expect(find.text('post 0'), findsOneWidget);

      Offset shift() => tester
          .widget<Transform>(find.descendant(
              of: find.byType(OverflowBox), matching: find.byType(Transform)))
          .transform
          .getTranslation()
          .let((v) => Offset(v.x, v.y));

      expect(shift(), Offset.zero);
      offset.value = 1000;
      await tester.pump();
      expect(shift().dy, closeTo(-350, 0.01));
      // Wraps after one tile (1600 px of drift).
      offset.value = 1000 + 1600 / 0.35;
      await tester.pump();
      expect(shift().dy, closeTo(-350, 0.01));
      // iOS overscroll at the top gives a negative offset; still in range.
      offset.value = -40;
      await tester.pump();
      expect(shift().dy, inInclusiveRange(-1600, 0));
      expect(tester.takeException(), isNull);
    });
  }
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
