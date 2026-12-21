import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/features/map/services/place_search.dart';
import 'package:back_in_249/features/post_creation/pages/location_picker_page.dart';

Map<String, dynamic> _hit(String name, String display, double lat, double lon,
        [String type = 'place_of_worship']) =>
    {
      'name': name,
      'display_name': display,
      'lat': '$lat',
      'lon': '$lon',
      'addresstype': type,
    };

http.Response _json(Object body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)), 200,
    headers: {'content-type': 'application/json; charset=utf-8'});

class _FakeSearch extends PlaceSearch {
  _FakeSearch(this.answer) : super(client: MockClient((_) async => _json([])));
  final Future<List<PlaceResult>> Function(String q) answer;
  final queries = <String>[];
  @override
  Future<List<PlaceResult>> search(String query, {String lang = 'en'}) {
    queries.add('$lang:$query');
    return answer(query);
  }
}

void main() {
  group('PlaceResult.fromNominatim', () {
    test('short name, the end of the address, zoom by size', () {
      final r = PlaceResult.fromNominatim(_hit(
          'Al-Nilein Mosque',
          'Al-Nilein Mosque, Nile Street, Al-Mulazmeen, Omdurman, '
              'Khartoum, Sudan',
          15.62,
          32.49))!;
      expect(r.name, 'Al-Nilein Mosque');
      expect(r.detail, 'Omdurman, Khartoum, Sudan');
      expect(r.point, const LatLng(15.62, 32.49));
      expect(r.zoom, 16);
      expect(
          PlaceResult.fromNominatim(
                  _hit('Kassala', 'Kassala, Sudan', 15.4, 36.4, 'city'))!
              .zoom,
          12);
    });

    test('Arabic addresses keep the Arabic comma', () {
      final r = PlaceResult.fromNominatim(
          _hit('أمدرمان', 'أمدرمان، ولاية الخرطوم، السودان', 15.6, 32.4, 'city'),
          lang: 'ar')!;
      expect(r.name, 'أمدرمان');
      expect(r.detail, 'ولاية الخرطوم، السودان');
    });

    test('no name: falls back to the first part; no coordinates: skipped', () {
      final r = PlaceResult.fromNominatim(
          {'display_name': 'Tuti Island, Khartoum', 'lat': '15.6', 'lon': '32.5'})!;
      expect(r.name, 'Tuti Island');
      expect(r.detail, 'Khartoum');
      expect(PlaceResult.fromNominatim({'name': 'x'}), isNull);
    });
  });

  group('PlaceSearch', () {
    test('searches Sudan first and identifies the app', () async {
      final requests = <http.Request>[];
      final search = PlaceSearch(
        minInterval: Duration.zero,
        client: MockClient((req) async {
          requests.add(req);
          return _json([_hit('Tuti', 'Tuti, Khartoum, Sudan', 15.6, 32.5)]);
        }),
      );
      final results = await search.search('  Tuti ', lang: 'ar');
      expect(results.single.name, 'Tuti');
      expect(requests, hasLength(1));
      final q = requests.single.url.queryParameters;
      expect(requests.single.url.host, 'nominatim.openstreetmap.org');
      expect(q['q'], 'Tuti');
      expect(q['countrycodes'], 'sd');
      expect(q['accept-language'], 'ar');
      expect(q['format'], 'jsonv2');
      expect(requests.single.headers['User-Agent'], contains('back_in_249'));
    });

    test('nothing in Sudan: searches the world; answers are remembered',
        () async {
      final requests = <Uri>[];
      final search = PlaceSearch(
        minInterval: Duration.zero,
        client: MockClient((req) async {
          requests.add(req.url);
          return req.url.queryParameters.containsKey('countrycodes')
              ? _json([])
              : _json([_hit('Cairo', 'Cairo, Egypt', 30.0, 31.2, 'city')]);
        }),
      );
      expect((await search.search('Cairo')).single.name, 'Cairo');
      expect(requests, hasLength(2));
      expect(requests.last.queryParameters.containsKey('countrycodes'), isFalse);
      await search.search('cairo');
      expect(requests, hasLength(2), reason: 'second search is cached');
    });

    test('too short: no request; server error: throws', () async {
      var calls = 0;
      final search = PlaceSearch(
        minInterval: Duration.zero,
        client: MockClient((_) async {
          calls++;
          return http.Response('busy', 503);
        }),
      );
      expect(await search.search('a'), isEmpty);
      expect(calls, 0);
      expect(search.search('Khartoum'), throwsA(isA<http.ClientException>()));
    });

    test('spaces requests at least a second apart', () async {
      final times = <DateTime>[];
      final search = PlaceSearch(
        minInterval: const Duration(milliseconds: 300),
        client: MockClient((_) async {
          times.add(DateTime.now());
          return _json([]);
        }),
      );
      await search.search('nowhere one');
      expect(times, hasLength(2));
      expect(times[1].difference(times[0]).inMilliseconds,
          greaterThanOrEqualTo(290));
    });
  });

  group('LocationPickerPage search', () {
    Future<_FakeSearch> pump(WidgetTester tester,
        Future<List<PlaceResult>> Function(String q) answer,
        {void Function(PickedPlace?)? onPop}) async {
      final fake = _FakeSearch(answer);
      await tester.pumpWidget(ProviderScope(
        overrides: [placeSearchProvider.overrideWithValue(fake)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  final r = await Navigator.of(context).push<PickedPlace>(
                      MaterialPageRoute(
                          builder: (_) => const LocationPickerPage()));
                  onPop?.call(r);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return fake;
    }

    testWidgets('search, pick a result, confirm with its name',
        (tester) async {
      PickedPlace? popped;
      final fake = await pump(
          tester,
          (_) async => [
                const PlaceResult(
                    name: 'Al-Nilein Mosque',
                    detail: 'Omdurman, Khartoum, Sudan',
                    point: LatLng(15.62, 32.49),
                    zoom: 16),
              ],
          onPop: (r) => popped = r);

      expect(find.text('Or tap the map to drop a pin'), findsOneWidget);
      expect(find.text('Use this location'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('place-search-field')), 'nilein');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(fake.queries, ['en:nilein']);
      expect(find.text('Omdurman, Khartoum, Sudan'), findsOneWidget);

      await tester.tap(find.text('Omdurman, Khartoum, Sudan'));
      await tester.pumpAndSettle();
      expect(find.text('Omdurman, Khartoum, Sudan'), findsNothing);

      await tester.tap(find.text('Use this location'));
      await tester.pumpAndSettle();
      expect(popped?.name, 'Al-Nilein Mosque');
      expect(popped?.point, const LatLng(15.62, 32.49));
    });

    testWidgets('says so when nothing is found or the search fails',
        (tester) async {
      var fail = false;
      await pump(tester, (_) async {
        if (fail) throw http.ClientException('offline');
        return const [];
      });
      await tester.enterText(
          find.byKey(const Key('place-search-field')), 'zzzz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('No places found. Try another spelling, or tap the map.'),
          findsOneWidget);

      fail = true;
      // The keyboard closes after a search; the arrow button searches again.
      await tester.tap(find.byIcon(Icons.arrow_forward));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't search. Check your connection, or tap the map."),
          findsOneWidget);
    });
  });
}
