import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, debugPrint, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';

/// Checks once per launch whether a newer build is available.
///
/// Android: Google Play's in-app update (a flexible update downloads in the
/// background, then offers a restart; a high-priority update set in Play
/// Console is forced as an immediate update). It only works for builds that
/// were installed from Play, so sideloaded APKs quietly skip it.
///
/// iOS: looks the app up on the App Store and offers to open its page. Until
/// the app is live on the App Store (TestFlight only) the lookup is empty and
/// nothing is shown.
class AppUpdateService {
  AppUpdateService._();

  static const String _iosBundleId = 'com.t2h2soft.backIn249';
  static bool _checked = false;

  static Future<void> check(BuildContext context) async {
    if (_checked || kIsWeb) return;
    _checked = true;
    try {
      if (Platform.isAndroid) {
        await _checkAndroid(context);
      } else if (Platform.isIOS) {
        await _checkIos(context);
      }
    } catch (e) {
      // Not installed from the store, offline, etc. -- never bother the user.
      debugPrint('Update check skipped: $e');
    }
  }

  static Future<void> _checkAndroid(BuildContext context) async {
    final info = await InAppUpdate.checkForUpdate();
    if (info.updateAvailability != UpdateAvailability.updateAvailable) return;

    if (info.immediateUpdateAllowed && info.updatePriority >= 4) {
      await InAppUpdate.performImmediateUpdate();
      return;
    }
    if (!info.flexibleUpdateAllowed) return;

    final result = await InAppUpdate.startFlexibleUpdate();
    if (result != AppUpdateResult.success || !context.mounted) return;

    final l = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(days: 1),
        content: Text(l.updateDownloaded),
        action: SnackBarAction(
          label: l.updateRestart,
          onPressed: () => InAppUpdate.completeFlexibleUpdate(),
        ),
      ),
    );
  }

  static Future<void> _checkIos(BuildContext context) async {
    final res = await http
        .get(Uri.parse(
            'https://itunes.apple.com/lookup?bundleId=$_iosBundleId'))
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return;
    final results = (jsonDecode(res.body)['results'] as List?) ?? const [];
    if (results.isEmpty) return; // not on the App Store yet

    final store = results.first as Map<String, dynamic>;
    final latest = store['version'] as String?;
    final url = store['trackViewUrl'] as String?;
    if (latest == null || url == null) return;

    final current = (await PackageInfo.fromPlatform()).version;
    if (!_isNewer(latest, current) || !context.mounted) return;

    final l = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.updateAvailableTitle),
        content: Text(l.updateAvailableBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.updateLater)),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
            child: Text(l.updateNow),
          ),
        ],
      ),
    );
  }

  /// True when dotted version [a] is greater than [b] (1.10.0 > 1.9.3).
  static bool _isNewer(String a, String b) {
    List<int> parts(String v) => v
        .split('.')
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final x = parts(a), y = parts(b);
    for (var i = 0; i < (x.length > y.length ? x.length : y.length); i++) {
      final xi = i < x.length ? x[i] : 0, yi = i < y.length ? y[i] : 0;
      if (xi != yi) return xi > yi;
    }
    return false;
  }

  @visibleForTesting
  static bool isNewer(String a, String b) => _isNewer(a, b);
}
