import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// A native ad styled to sit inline in the feed between posts, using
/// AdMob's built-in medium template (no custom native layout needed).
///
/// Release builds only show ads when real *native* ad unit IDs are supplied at
/// build time (`--dart-define=ADMOB_NATIVE_ANDROID=ca-app-pub-.../...` and
/// `--dart-define=ADMOB_NATIVE_IOS=...`; create them in the AdMob console as
/// "Native advanced" units). Without them no ads are requested — Google's test
/// units must never reach real users (they show a validator popup and earn
/// nothing). Debug builds use Google's test units.
class NativeAdCard extends StatefulWidget {
  static const String _releaseAndroidId =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _releaseIosId = String.fromEnvironment('ADMOB_NATIVE_IOS');
  static const String _testAndroidId = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testIosId = 'ca-app-pub-3940256099942544/3986624511';

  static String get _unitId {
    if (kIsWeb) return '';
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (kDebugMode) return android ? _testAndroidId : _testIosId;
    return android ? _releaseAndroidId : _releaseIosId;
  }

  /// Whether the feed should reserve ad slots at all.
  static bool get enabled => _unitId.isNotEmpty;

  final String adUnitId;

  NativeAdCard({super.key}) : adUnitId = _unitId;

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
