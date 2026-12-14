import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:app_links/app_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/pages/post_page.dart';
import 'package:back_in_249/features/profile/pages/profile.dart';

class FirebaseHostingLinkService {
  static const String hostingDomain = 'mobile-back-in-249.web.app';
  static const String testFlightUrl = 'https://testflight.apple.com/join/9J1eTnfS';
  static const String playStoreId = 'com.t2h2soft.back_in_249';
  static final AppLinks _appLinks = AppLinks();

  // Generate Firebase Hosting link for posts
  static String generatePostLink(String postId) {
    return 'https://$hostingDomain/post?id=$postId';
  }

  // Generate profile sharing link
  static String generateProfileLink(String userId) {
    return 'https://$hostingDomain/profile?id=$userId';
  }

  // Generate platform-specific deep link
  static String generateDeepLink(String postId) {
    return 'yourapp://post/$postId';
  }

  // Share post with Firebase Hosting link
  static Future<void> sharePost(PostModel post, BuildContext context) async {
    try {
      // Check if post can be shared (not from private users unless followed)
      final canShare = await _canSharePost(post);
      if (!canShare && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.cannotSharePost),
          ),
        );
        return;
      }

      final String hostingLink = generatePostLink(post.id);
      if (!context.mounted) return;
      final l = AppLocalizations.of(context)!;
      // The post link goes first so chat apps build their preview card from
      // it (title + thumbnail come from the share page, not from this text).
      final String shareText = '${l.shareCheckOutPost}\n'
          '${l.shareByLabel}: ${post.name}\n\n'
          '$hostingLink\n\n'
          '${l.shareGetApp}:\n'
          'Android: https://play.google.com/store/apps/details?id=$playStoreId\n'
          'iPhone: $testFlightUrl';

      await SharePlus.instance.share(ShareParams(
        text: shareText,
        subject: '${l.shareCheckOutPost} ${post.name}',
      ));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.errorSharing}: $error'),
          ),
        );
      }
    }
  }

  // Share user profile
  static Future<void> shareProfile(
      String userId, String userName, BuildContext context) async {
    try {
      final String profileLink = generateProfileLink(userId);
      if (!context.mounted) return;
      final l = AppLocalizations.of(context)!;
      final String shareText = '${l.shareProfileText(userName)}\n'
          '$profileLink\n\n'
          '${l.shareGetApp}:\n'
          'Android: https://play.google.com/store/apps/details?id=$playStoreId\n'
          'iPhone: $testFlightUrl';

      await SharePlus.instance.share(
        ShareParams(text: shareText, subject: l.shareProfileText(userName)),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.errorSharing}: $error'),
          ),
        );
      }
    }
  }

  static Future<bool> _canSharePost(PostModel post) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final auth = FirebaseAuth.instance;

      // You can always share your own posts.
      if (auth.currentUser?.uid == post.userId) return true;

      final userDoc =
          await firestore.collection('users').doc(post.userId).get();
      final isPrivateUser = userDoc.data()?['isPrivate'] ?? false;

      if (!isPrivateUser) return true;

      // If private user, check if current user follows them
      final currentUser = auth.currentUser;
      if (currentUser == null) return false;

      final currentUserDoc =
          await firestore.collection('users').doc(currentUser.uid).get();
      final following =
          List<String>.from(currentUserDoc.data()?['following'] ?? []);

      return following.contains(post.userId);
    } catch (e) {
      // A flaky connection must not read as "private". The share page itself
      // only ever reveals posts from public accounts, so allowing is safe.
      return true;
    }
  }

  // Handle incoming links from Firebase Hosting using app_links
  static Future<void> handleIncomingLinks(BuildContext context) async {
    try {
      // Handle initial link when app is opened from a link
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null && context.mounted) {
        _processFirebaseHostingLink(initialUri, context);
      }
      // Listen for incoming links while app is running
      _appLinks.uriLinkStream.listen((Uri uri) {
        if (!context.mounted) return;
        _processFirebaseHostingLink(uri, context);
      });
    } catch (e) {
      rethrow;
    }
  }

  static void _processFirebaseHostingLink(Uri uri, BuildContext context) {
    // Handle Firebase Hosting links (web links)
    if (uri.host ==
        hostingDomain
            .replaceFirst('https://', '')
            .replaceFirst('http://', '')) {
      if (uri.path == '/post' && uri.queryParameters.containsKey('id')) {
        final String postId = uri.queryParameters['id']!;
        _navigateToPost(context, postId);
      } else if (uri.path == '/profile' &&
          uri.queryParameters.containsKey('id')) {
        final String userId = uri.queryParameters['id']!;
        _navigateToProfile(context, userId);
      }
    }
    // Handle custom scheme links (app deep links)
    else if (uri.scheme == 'yourapp') {
      if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'post') {
        if (uri.pathSegments.length > 1) {
          final String postId = uri.pathSegments[1];
          _navigateToPost(context, postId);
        }
      } else if (uri.pathSegments.isNotEmpty &&
          uri.pathSegments.first == 'profile') {
        if (uri.pathSegments.length > 1) {
          final String userId = uri.pathSegments[1];
          _navigateToProfile(context, userId);
        }
      }
    }
    // Handle Universal Links (iOS) and App Links (Android)
    else if (uri.host == 'yourdomain.com' ||
        uri.host == 'mobile-back-in-249.web.app') {
      if (uri.path == '/post' && uri.queryParameters.containsKey('id')) {
        final String postId = uri.queryParameters['id']!;
        _navigateToPost(context, postId);
      } else if (uri.path == '/profile' &&
          uri.queryParameters.containsKey('id')) {
        final String userId = uri.queryParameters['id']!;
        _navigateToProfile(context, userId);
      }
    }
  }

  static Future<void> _navigateToPost(
      BuildContext context, String postId) async {
    try {
      // Fetch the post from Firestore
      final post = await _fetchPostById(postId);

      if (post != null && context.mounted) {
        // Use a delay to ensure context is available
        Future.delayed(Duration.zero, () {
          if (!context.mounted) return;

          // Clear navigation stack and navigate to post
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => PostPage(post: post),
            ),
            (route) => route.isFirst,
          );
        });
      } else if (context.mounted) {
        // Show error if post not found
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.postNotFound)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.errorLoadingPost)),
        );
      }
    }
  }

  static Future<void> _navigateToProfile(
      BuildContext context, String userId) async {
    // Implement navigation to user profile
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Navigate to profile: $userId')),
      );
      // You would typically navigate to a ProfilePage here
      Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePage(userId: userId)));
    }
  }

  // Launch Firebase Hosting link
  static Future<void> launchHostingLink(String postId) async {
    final String url = generatePostLink(postId);
    final Uri uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.inAppWebView, // Opens in app web view
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<PostModel?> _fetchPostById(String postId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .get();

      if (doc.exists) {
        final post = doc.data() as Map<String, dynamic>;
        return PostModel.fromMap(post);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
