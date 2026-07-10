import 'dart:io';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MyBannerAdWidget extends StatefulWidget {
  /// The requested size of the banner. Defaults to [AdSize.banner].
  final AdSize adSize;

  /// Callback when ad fails to load
  final Function(LoadAdError)? onAdFailed;

  /// Callback when ad loads successfully
  final Function()? onAdLoaded;

  static const String androidAdUnitId =
      'ca-app-pub-2404850250749919/5482951143';
  static const String iosAdUnitId = 'ca-app-pub-2404850250749919/5482951143';

  final String adUnitId;

  MyBannerAdWidget({
    super.key,
    this.adSize = AdSize.banner,
    this.onAdFailed,
    this.onAdLoaded,
  }) : adUnitId = Platform.isAndroid ? androidAdUnitId : iosAdUnitId;

  @override
  State<MyBannerAdWidget> createState() => _MyBannerAdWidgetState();
}

class _MyBannerAdWidgetState extends State<MyBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoading = true;
  bool _loadFailed = false;
  int _retryAttempt = 0;
  LoadAdError? lastError;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  static const int _maxRetryAttempts = 3;
  static const Duration _initialRetryDelay = Duration(seconds: 10);
  static const Duration _maxRetryDelay = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
RequestConfiguration(testDeviceIds: ["9EB05A754C78DAF4C995941ABF088305"]);
    _loadAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _logAdEvent(String eventName,
      {Map<String, dynamic>? params}) async {
    try {
      await _analytics.logEvent(
        name: 'admob_$eventName',
        parameters: {
          'ad_type': 'banner',
          'ad_unit_id': widget.adUnitId,
          'platform': Platform.operatingSystem,
          if (params != null) ...params,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  void _loadAd() {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });

    BannerAd(
      size: widget.adSize,
      adUnitId: widget.adUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _logAdEvent('loaded');
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoading = false;
            _loadFailed = false;
            _retryAttempt = 0;
          });
          widget.onAdLoaded?.call();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _logAdEvent('failed', params: {
            'error_code': error.code,
            'error_message': error.message,
            'retry_attempt': _retryAttempt,
          });

          if (!mounted) return;

          setState(() {
            lastError = error;
            _loadFailed = true;
            _isLoading = false;
          });
          widget.onAdFailed?.call(error);

          _handleAdFailure(error);
        },
        onAdImpression: (ad) => _logAdEvent('impression'),
        onAdClicked: (ad) => _logAdEvent('click'),
        onAdClosed: (ad) => _logAdEvent('closed'),
        onAdOpened: (ad) => _logAdEvent('opened'),
      ),
    ).load();
  }

  void _handleAdFailure(LoadAdError error) {
    if (_retryAttempt >= _maxRetryAttempts) {
      return;
    }

    final retryDelay = _calculateRetryDelay();
    Future.delayed(retryDelay, () {
      if (!mounted) return;
      setState(() => _retryAttempt++);
      _loadAd();
    });
  }

  Duration _calculateRetryDelay() {
    // Exponential backoff with jitter
    final baseDelay = _initialRetryDelay * (1 << _retryAttempt);
    final jitter =
        Duration(milliseconds: (baseDelay.inMilliseconds * 0.2).toInt());
    final delay = baseDelay + jitter;

    return delay.compareTo(_maxRetryDelay) > 0 ? _maxRetryDelay : delay;
  }

  Widget _buildErrorWidget() {
    return Container(
      width: widget.adSize.width.toDouble(),
      height: widget.adSize.height.toDouble(),
      color: Colors.grey[200],
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.grey),
          if (_retryAttempt < _maxRetryAttempts) ...[],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const SizedBox.shrink(); // Don't render ads on web
    }
    return SafeArea(
      child: SizedBox(
        width: widget.adSize.width.toDouble(),
        height: widget.adSize.height.toDouble(),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
                ? _maxRetryAttempts >= 0
                    ? SizedBox.shrink()
                    : _buildErrorWidget()
                : _bannerAd != null
                    ? AdWidget(ad: _bannerAd!)
                    : const SizedBox(),
      ),
    );
  }
}
