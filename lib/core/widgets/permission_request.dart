import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/features/notifications/services/notifications_channels.dart';

class NotificationPermissionRequest extends ConsumerStatefulWidget {
  final String? userId;
  final VoidCallback? onPermissionGranted;
  final VoidCallback? onPermissionDenied;

  const NotificationPermissionRequest({
    super.key,
    this.userId,
    this.onPermissionGranted,
    this.onPermissionDenied,
  });

  @override
  NotificationPermissionRequestState createState() => NotificationPermissionRequestState();
}

class NotificationPermissionRequestState extends ConsumerState<NotificationPermissionRequest> {
  bool _isLoading = false;
  String _statusMessage = '';
  bool _canRequest = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionStatus();
  }

  Future<void> _checkPermissionStatus() async {
    final status = await NotificationsServices.getNotificationPermissionStatus();
    setState(() {
      _canRequest = status == AuthorizationStatus.notDetermined || 
                   status == AuthorizationStatus.denied;
    });
  }

  Future<void> _requestPermission() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });

    try {
      final granted = await NotificationsServices.requestNotificationPermission();
      
      if (granted) {
        _statusMessage = 'Notifications enabled!';
        if (widget.userId != null) {
          await NotificationsServices.saveFCMTokenToServer(widget.userId!);
        }
        widget.onPermissionGranted?.call();
      } else {
        _statusMessage = 'Please enable notifications in browser settings';
        widget.onPermissionDenied?.call();
      }
    } catch (e) {
      _statusMessage = 'Error requesting permission';
    } finally {
      setState(() {
        _isLoading = false;
        _canRequest = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_canRequest) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Enable Notifications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Get notified about new followers, reactions, and messages',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            CircularProgressIndicator.adaptive()
          else
            ElevatedButton(
              onPressed: _requestPermission,
              child: Text(AppLocalizations.of(context)!.enableNotifications),
            ),
          if (_statusMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                _statusMessage,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}