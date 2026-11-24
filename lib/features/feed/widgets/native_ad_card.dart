import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// A native ad styled to sit inline in the feed between posts, using
/// AdMob's built-in medium template (no custom native layout needed).
///
/// IMPORTANT: [androidAdUnitId]/[iosAdUnitId] are Google's *test* native ad
/// unit IDs -- they always serve a placeholder ad and never earn revenue.
/// Replace them with real native ad unit IDs created in the AdMob console
/// (the existing banner ad already has its own real unit:
/// `ca-app-pub-2404850250749919/5482951143` in banner_ad_widget.dart --
/// native ads need a *separate* unit ID of their own, created as a
/// "Native advanced" ad unit under the same app).
class NativeAdCard extends StatefulWidget {
  static const String androidAdUnitId =
      'ca-app-pub-3940256099942544/2247696110'; // Google test unit
  static const String iosAdUnitId =
      'ca-app-pub-3940256099942544/3986624511'; // Google test unit

  final String adUnitId;

  NativeAdCard({super.key})
      : adUnitId = Platform.isAndroid ? androidAdUnitId : iosAdUnitId;

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;
  bool _loadFailed = false;
  bool _hasStartedLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // _loadAd() reads Theme.of(context) to style the ad -- that isn't
    // available yet in initState(), only from here onward. Guarded so the
    // ad is only requested once, not on every dependency change (e.g. a
    // theme toggle).
    if (!_hasStartedLoading) {
      _hasStartedLoading = true;
      _loadAd();
    }
  }

  void _loadAd() {
    NativeAd(
      adUnitId: widget.adUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: Theme.of(context).cardColor,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Theme.of(context).primaryColor,
          style: NativeTemplateFontStyle.bold,
          size: 14.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Theme.of(context).textTheme.bodyLarge?.color,
          style: NativeTemplateFontStyle.bold,
          size: 16.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Theme.of(context).textTheme.bodyLarge?.color,
          style: NativeTemplateFontStyle.normal,
          size: 14.0,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _nativeAd = ad as NativeAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() => _loadFailed = true);
        },
      ),
    ).load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ads aren't configured for web; collapse rather than reserve space.
    if (kIsWeb || _loadFailed || !_isLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: SizedBox(
        height: 320,
        child: AdWidget(ad: _nativeAd!),
      ),
    );
  }
}
