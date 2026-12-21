import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/features/feed/services/images_preloader.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/models/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

PostModel _post() => PostModel(
      id: 'p1',
      userId: 'u1',
      timestamp: DateTime(2026, 1, 1),
      image: const ['https://example.com/a.jpg'],
      location: 'Khartoum',
      caption: 'c',
      emojis: const {},
      totalReactions: 0,
      name: 'n',
      handler: 'h',
      profilePicUrl: '',
      bio: '',
    );

class _Observer extends NavigatorObserver {
  final pushed = <Route<dynamic>>[];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previous) =>
      pushed.add(route);
}

Future<_Observer> _pump(WidgetTester tester) async {
  final observer = _Observer();
  await tester.pumpWidget(MaterialApp(
    navigatorKey: RootKey.navigatorKey,
    navigatorObservers: [observer],
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: Text('home')),
  ));
  return observer;
}

void main() {
  setUp(() => NotificationsServices.homeMounts = 1);
  tearDown(() => NotificationsServices.homeMounts = 0);

  testWidgets('tapping a reaction notification pushes the post page',
      (tester) async {
    final observer = await _pump(tester);
    NotificationsServices.loadPost = (id) async => id == 'p1' ? _post() : null;
    final before = observer.pushed.length;
    await tester.runAsync(() => NotificationsServices.navigateForNotification(
        type: 'reaction', creatorId: 'c', receiverId: 'r', postId: 'p1'));
    expect(observer.pushed.length, before + 1);
    expect(observer.pushed.last, isA<MaterialPageRoute>());
  });

  testWidgets('a post that cannot be loaded shows a message, not silence',
      (tester) async {
    await _pump(tester);
    NotificationsServices.loadPost = (_) async => null;
    await tester.runAsync(() => NotificationsServices.navigateForNotification(
        type: 'reaction', creatorId: 'c', receiverId: 'r', postId: 'gone'));
    await tester.pump();
    expect(find.text('This post is no longer available'), findsOneWidget);
    expect(find.byType(PostPage), findsNothing);
  });
}
