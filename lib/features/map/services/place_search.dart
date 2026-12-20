import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:back_in_249/features/map/map_constants.dart';

/// One search hit: a short [name] ("Al-Nilein Mosque"), the rest of the
/// address as [detail] ("Omdurman, Khartoum, Sudan"), where it is, and a map
/// zoom that suits its size (a country is shown wider than a building).
@immutable
class PlaceResult {
  const PlaceResult({
    required this.name,
    required this.detail,
    required this.point,
    required this.zoom,
  });

  final String name;
  final String detail;
  final LatLng point;
  final double zoom;

  /// Parses one Nominatim `jsonv2` result; null if it has no coordinates.
  static PlaceResult? fromNominatim(Map<String, dynamic> json,
      {String lang = 'en'}) {
    final lat = double.tryParse('${json['lat']}');
    final lon = double.tryParse('${json['lon']}');
    if (lat == null || lon == null) return null;
    final display = (json['display_name'] as String? ?? '').trim();
    final parts = display
        .split(RegExp(r'[,،]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    var name = (json['name'] as String? ?? '').trim();
    if (name.isEmpty) name = parts.isEmpty ? display : parts.first;
    final rest = parts.where((p) => p != name).toList();
    // Long addresses: keep the end (area, city, country), which is what
    // tells two places of the same name apart.
    final detail =
        (rest.length > 3 ? rest.sublist(rest.length - 3) : rest)
            .join(lang == 'ar' ? '، ' : ', ');
    return PlaceResult(
      name: name,
      detail: detail,
      point: LatLng(lat, lon),
      zoom: _zoomFor(json['addresstype'] as String? ?? json['type'] as String?),
    );
  }

  static double _zoomFor(String? type) => switch (type) {
        'country' => 5,
        'state' || 'region' || 'province' => 7,
        'county' || 'district' || 'municipality' => 10,
        'city' || 'town' => 12,
        'village' || 'suburb' || 'neighbourhood' || 'quarter' => 14,
        _ => 16,
      };
}

/// Looks places up by name with OpenStreetMap's Nominatim, the same map data
/// the app already shows. Sudan is searched first; only if nothing there
/// matches is the rest of the world searched, since most memories here are
/// Sudanese places but some are not.
///
/// Nominatim's usage policy asks for at most one request a second, an app
/// identifier, and no search-as-you-type, so this searches when the person
/// presses search, spaces requests out and remembers answers.
class PlaceSearch {
  PlaceSearch({http.Client? client, this.minInterval = const Duration(seconds: 1)})
      : _client = client ?? http.Client();

  static const _host = 'nominatim.openstreetmap.org';

  final http.Client _client;
  final Duration minInterval;
  final Map<String, List<PlaceResult>> _cache = {};
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  /// Places matching [query], in [lang] ("ar" or "en") where OSM has the
  /// name in that language. Throws on network or server errors.
  Future<List<PlaceResult>> search(String query, {String lang = 'en'}) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final key = '$lang|${q.toLowerCase()}';
    final cached = _cache[key];
    if (cached != null) return cached;

    var results = await _fetch(q, lang, sudanOnly: true);
    if (results.isEmpty) results = await _fetch(q, lang, sudanOnly: false);
    return _cache[key] = results;
  }

  Future<List<PlaceResult>> _fetch(String q, String lang,
      {required bool sudanOnly}) async {
    final wait = minInterval - DateTime.now().difference(_last);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    _last = DateTime.now();

    final uri = Uri.https(_host, '/search', {
      'q': q,
      'format': 'jsonv2',
      'limit': '8',
      'accept-language': lang,
      if (sudanOnly) 'countrycodes': 'sd',
    });
    final res = await _client.get(uri, headers: {
      // Browsers don't let web pages set User-Agent; Nominatim then goes by
      // the Referer, which the browser sends itself.
      if (!kIsWeb) 'User-Agent': '$kMapUserAgent (Back in 249 app)',
      'Accept-Language': lang,
    }).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw http.ClientException('Place search failed: ${res.statusCode}', uri);
    }
    final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map((j) => PlaceResult.fromNominatim(j, lang: lang))
        .whereType<PlaceResult>()
        .toList();
  }
}
