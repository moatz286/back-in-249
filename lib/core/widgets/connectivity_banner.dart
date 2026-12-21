import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/connectivity/internet_connection_provider.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';

/// Wraps the whole app and slides in a slim banner when the connection drops
/// ("No internet connection"), then briefly shows "Back online" when it returns.
class ConnectivityBanner extends ConsumerStatefulWidget {
  const ConnectivityBanner({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends ConsumerState<ConnectivityBanner> {
  bool _showRestored = false;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(internetConnectionProvider, (prev, online) {
      _hideTimer?.cancel();
      if (online && prev == false) {
        setState(() => _showRestored = true);
        _hideTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(() => _showRestored = false);
        });
      } else if (!online) {
        setState(() => _showRestored = false);
      }
    });

    final online = ref.watch(internetConnectionProvider);
    final l = AppLocalizations.of(context);
    final visible = !online || _showRestored;
    final color = online ? const Color(0xFF2E7D32) : const Color(0xFFB3261E);

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: visible && l != null
              ? Material(
                  color: color,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                              online
                                  ? Icons.wifi_rounded
                                  : Icons.wifi_off_rounded,
                              size: 16,
                              color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              online ? l.backOnlineBanner : l.noInternetBanner,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // The banner already covers the status bar when shown, so the page
          // below must not add that inset a second time.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: visible,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
