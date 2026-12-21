import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/widgets/connectivity_banner.dart';

class _FakeConnection extends InternetConnectionNotifier {
  _FakeConnection() : super(skipRealCheck: true);
  void set(bool v) => state = v;
}

void main() {
  testWidgets('shows a banner while offline, then "Back online", then hides',
      (tester) async {
    final fake = _FakeConnection();
    await tester.pumpWidget(ProviderScope(
      overrides: [internetConnectionProvider.overrideWith((_) => fake)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ConnectivityBanner(child: child!),
        home: const Scaffold(body: Text('page')),
      ),
    ));

    expect(find.text('No internet connection'), findsNothing);

    fake.set(false);
    await tester.pumpAndSettle();
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('page'), findsOneWidget);

    fake.set(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Back online'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Back online'), findsNothing);
    expect(find.text('No internet connection'), findsNothing);
  });
}
