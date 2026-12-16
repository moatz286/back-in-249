import 'dart:io';

import 'package:exif/exif.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:photo_manager/photo_manager.dart' hide LatLng;

/// Where and when a photo was taken, read from its EXIF data / the media
/// store. Either part may be missing (screenshots, downloaded images, or
/// photos taken with location tagging off).
class PhotoMeta {
  final LatLng? location;
  final DateTime? takenAt;
  const PhotoMeta({this.location, this.takenAt});

  bool get isEmpty => location == null && takenAt == null;

  /// Reads from a gallery asset. Location needs ACCESS_MEDIA_LOCATION on
  /// Android 10+ (requested alongside the gallery permission).
  static Future<PhotoMeta> fromAsset(AssetEntity asset, {File? file}) async {
    LatLng? loc;
    DateTime? date;

    try {
      final ll = await asset.latlngAsync();
      if (ll != null && !(ll.latitude == 0 && ll.longitude == 0)) {
        loc = LatLng(ll.latitude, ll.longitude);
      }
    } catch (e) {
      debugPrint('latlngAsync failed: $e');
    }

    // EXIF straight from the file: DateTimeOriginal is the real capture time,
    // and the GPS tags are a second chance if the media store had none.
    try {
      final f = file ?? await asset.originFile ?? await asset.file;
      if (f != null) {
        final exifMeta = await fromBytes(await _head(f));
        loc ??= exifMeta.location;
        date = exifMeta.takenAt;
      }
    } catch (e) {
      debugPrint('EXIF read failed: $e');
    }

    date ??= asset.createDateTime;
    // Media stores report 1970 for photos with no date.
    if (date.year < 1990) date = null;
    return PhotoMeta(location: loc, takenAt: date);
  }

  /// Reads from raw image bytes (used on web and as a fallback).
  static Future<PhotoMeta> fromBytes(Uint8List bytes) async {
    final data = await readExifFromBytes(bytes);
    if (data.isEmpty) return const PhotoMeta();

    DateTime? date;
    for (final key in const [
      'EXIF DateTimeOriginal',
      'EXIF DateTimeDigitized',
      'Image DateTime',
    ]) {
      final raw = data[key]?.printable;
      date = _parseExifDate(raw);
      if (date != null) break;
    }

    LatLng? loc;
    final lat = _gpsValue(data['GPS GPSLatitude'], data['GPS GPSLatitudeRef']);
    final lon =
        _gpsValue(data['GPS GPSLongitude'], data['GPS GPSLongitudeRef']);
    if (lat != null && lon != null && !(lat == 0 && lon == 0)) {
      loc = LatLng(lat, lon);
    }
    return PhotoMeta(location: loc, takenAt: date);
  }

  // EXIF lives at the start of a JPEG; no need to read a 10 MB file.
  static Future<Uint8List> _head(File f) async {
    final raf = await f.open();
    try {
      final len = await raf.length();
      return await raf.read(len < 262144 ? len : 262144);
    } finally {
      await raf.close();
    }
  }

  // "2025:05:17 18:42:10"
  static DateTime? _parseExifDate(String? raw) {
    if (raw == null) return null;
    final m = RegExp(r'^(\d{4}):(\d{2}):(\d{2})[ T](\d{2}):(\d{2}):(\d{2})')
        .firstMatch(raw.trim());
    if (m == null) return null;
    final y = int.parse(m[1]!);
    if (y < 1990) return null;
    return DateTime(y, int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!),
        int.parse(m[5]!), int.parse(m[6]!));
  }

  static double? _gpsValue(IfdTag? tag, IfdTag? ref) {
    if (tag == null) return null;
    final values = tag.values.toList();
    if (values.length < 3) return null;
    double toD(dynamic r) =>
        r is Ratio ? r.numerator / r.denominator : (r as num).toDouble();
    final deg = toD(values[0]);
    final min = toD(values[1]);
    final sec = toD(values[2]);
    var result = deg + min / 60 + sec / 3600;
    final r = ref?.printable.trim().toUpperCase();
    if (r == 'S' || r == 'W') result = -result;
    return result;
  }
}

/// Short place name ("Omdurman, Khartoum") for a coordinate, or null when the
/// device has no geocoder / is offline.
Future<String?> reverseGeocodeName(LatLng point) async {
  try {
    final placemarks =
        await Geocoding().placemarkFromCoordinates(point.latitude, point.longitude)
            .timeout(const Duration(seconds: 6));
    if (placemarks.isEmpty) return null;
    final p = placemarks.first;
    final parts = <String>[
      if ((p.subLocality ?? '').isNotEmpty) p.subLocality!,
      if ((p.locality ?? '').isNotEmpty) p.locality!,
      if ((p.administrativeArea ?? '').isNotEmpty &&
          p.administrativeArea != p.locality)
        p.administrativeArea!,
    ];
    if (parts.isEmpty && (p.country ?? '').isNotEmpty) parts.add(p.country!);
    return parts.isEmpty ? null : parts.take(2).join(', ');
  } catch (e) {
    debugPrint('Reverse geocode failed: $e');
    return null;
  }
}
