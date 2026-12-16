import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/features/post_creation/services/photo_metadata.dart';

void main() {
  test('reads GPS position and capture date from EXIF', () async {
    final bytes = await File('test/fixtures/gps_photo.jpg').readAsBytes();
    final meta = await PhotoMeta.fromBytes(bytes);

    expect(meta.location, isNotNull);
    expect(meta.location!.latitude, closeTo(15.5007, 0.001));
    expect(meta.location!.longitude, closeTo(32.5599, 0.001));
    expect(meta.takenAt, DateTime(2019, 12, 19, 17, 30, 5));
  });

  test('returns empty metadata when the photo has no EXIF', () async {
    final bytes = await File('test/fixtures/no_exif.jpg').readAsBytes();
    final meta = await PhotoMeta.fromBytes(bytes);
    expect(meta.isEmpty, isTrue);
  });
}
