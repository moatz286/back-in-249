import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _shift(WidgetTester tester) => tester
    .widget<Transform>(find.descendant(
        of: find.byType(OverflowBox), matching: find.byType(Transform)))
    .transform
    .getTranslation()
    .y;

Widget _app({required Widget home, bool dark = false}) => MaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: home,
    );

void main() {
  for (final dark in [false, true]) {
    testWidgets('follows scrolling in its child (dark: $dark)', (tester) async {
      final controller = ScrollController();
      await tester.pumpWidget(_app(
        dark: dark,
        home: Scaffold(
          body: SudanWallpaper(
            child: ListView(
              controller: controller,
              children: List.generate(
                  40, (i) => SizedBox(height: 200, child: Text('post $i'))),
            ),
          ),
        ),
      ));
      expect(find.text('post 0'), findsOneWidget);
      expect(_shift(tester), 0);

      controller.jumpTo(1000);
      await tester.pump();
      expect(_shift(tester), closeTo(-350, 0.01));

      // Wraps after one full tile (3200 px of drift).
      controller.jumpTo(1000 + 3200 / 0.35);
      await tester.pump();
      expect(_shift(tester), closeTo(-350, 0.01));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('drifts on its own when animate is set', (tester) async {
    await tester.pumpWidget(_app(
      home: const Scaffold(
        body: SudanWallpaper(animate: true, child: Center(child: Text('x'))),
      ),
    ));
    final start = _shift(tester);
    await tester.pump(const Duration(seconds: 30));
    expect(_shift(tester), lessThan(start));
    expect(tester.takeException(), isNull);
  });

  testWidgets('stays still when the system asks for reduced motion',
      (tester) async {
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: _app(
        home: const Scaffold(
          body: SudanWallpaper(animate: true, child: SizedBox()),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 30));
    expect(_shift(tester), 0);
  });
}
