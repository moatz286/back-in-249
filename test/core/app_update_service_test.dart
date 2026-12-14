import 'package:flutter_test/flutter_test.dart';

import 'package:back_in_249/core/services/app_update_service.dart';

void main() {
  test('isNewer compares dotted versions numerically', () {
    expect(AppUpdateService.isNewer('1.1.5', '1.1.4'), isTrue);
    expect(AppUpdateService.isNewer('1.10.0', '1.9.3'), isTrue);
    expect(AppUpdateService.isNewer('2.0', '1.9.9'), isTrue);
    expect(AppUpdateService.isNewer('1.1.4', '1.1.4'), isFalse);
    expect(AppUpdateService.isNewer('1.1.4', '1.1.5'), isFalse);
    expect(AppUpdateService.isNewer('1.1', '1.1.0'), isFalse);
  });
}
