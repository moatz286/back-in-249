import 'package:back_in_249/features/feed/widgets/card_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('double tap on a post photo calls onDoubleTap once',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PostImages(
          images: const ['http://localhost/none.jpg'],
          location: '',
          onDoubleTap: () => taps++,
        ),
      ),
    ));
    await tester.pump();

    await tester.tap(find.byType(PostImages));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byType(PostImages));
    await tester.pump(const Duration(milliseconds: 100));
    expect(taps, 1);

    // The heart is shown, then hides itself.
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a single tap does not react', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PostImages(
          images: const ['http://localhost/none.jpg'],
          location: '',
          onDoubleTap: () => taps++,
        ),
      ),
    ));
    await tester.tap(find.byType(PostImages));
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 0);
  });
}
