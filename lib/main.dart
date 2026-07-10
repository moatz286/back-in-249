import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'dart:async' show Future;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../l10n/app_localizations.dart';
import 'firebase_options.dart';
import 'helpers/database_helper.dart';
import 'helpers/hive_config.dart';
import 'models/notification.dart';
import 'models/post.dart';
import 'pages/user_suggestions_page.dart';
import 'pages/auth_page.dart';
import 'pages/home.dart';
import 'pages/welcome_page.dart';
import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/notifications_channels.dart';
import 'providers/suggested_posts_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'services/images_preloader.dart';
import 'services/posts_preloader.dart';
import 'utils/theme.dart';
import 'widgets/loading.dart';

final initialPostsProvider = FutureProvider<List<PostModel>>((ref) async {
  return await PostPreloader.loadPublicPosts();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Hive first with proper error handling
    await _initializeHive();

    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize DatabaseHelper after Hive
    await DatabaseHelper.init();

    // Initialize App Check with proper error handling
    await _initializeAppCheck();

    // Initialize Firebase Messaging
    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    await NotificationsServices.initialize();

    // Set background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Initialize notification channels (mobile only)
    if (!kIsWeb) {
      await NotificationsServices.createNotificationChannels();
    }

    // Initialize ads only for mobile platforms
    await _initializeAds();

    // Request notification permission
    NotificationsServices.requestNotificationPermission();

    // Set system UI mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    runApp(
      ProviderScope(
        child: MyApp(),
      ),
    );
  } catch (error) {
    // Fallback: run app without some features but with proper error handling
    runApp(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                'App initialization failed. Please restart the app.\nError: $error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _initializeHive() async {
  try {
    if (kIsWeb) {
      await Hive.initFlutter();
    } else {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      Hive.init(appDocumentDir.path);
    }

    // Use the centralized Hive configuration
    await HiveConfig.init();
    await HiveConfig.openBoxes();
  } catch (e) {
    // If Hive fails completely, we can continue without it
  }
}

Future<void> _initializeAppCheck() async {
  try {
    if (kIsWeb) {
      // Web platform
      await FirebaseAppCheck.instance.activate(
        providerWeb:
            ReCaptchaV3Provider('6LfcBIUrAAAAAPUkpCDbpPjfceq5R1yIIDV1gHMX'),
      );
      debugPrint('App Check initialized for web');
    } else {
      // Mobile platforms
      if (defaultTargetPlatform == TargetPlatform.android) {
        await FirebaseAppCheck.instance.activate(
          androidProvider: AndroidProvider.playIntegrity,
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await FirebaseAppCheck.instance.activate(
          appleProvider: AppleProvider.appAttest,
        );
      }
    }
  } catch (e) {
    // Continue without App Check
  }
}

Future<void> _initializeAds() async {
  try {
    // Only initialize ads for mobile platforms
    if (kIsWeb) {
      return;
    }

    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await MobileAds.instance.initialize();
    } else {
    }
  } catch (e) {
    // Continue without ads
  }
}

// ... rest of your main.dart file remains the same ...

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final String status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _setupForegroundNotifications();

    // Handle web redirect for Google sign-in
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleWebRedirect();
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialPosts();
    });
  }

  Future<void> _handleWebRedirect() async {
    try {
      final userNotifier = ref.read(userProvider.notifier);
      await userNotifier.handleWebRedirectReturn(ref);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _loadInitialPosts() async {
    try {
      final posts = await PostPreloader.loadPublicPosts();
      if (posts.isNotEmpty && mounted) {
        ref.read(suggestedPostsProvider.notifier).seedPosts(posts);
      }
    } catch (_) {}
  }

  Future<void> _setupForegroundNotifications() async {
    if (kIsWeb) {
      return;
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null && userId == message.data['receiverId']) {
        final notificationProviderNotifier =
            ref.read(notificationProvider(userId).notifier);

        final notification = NotificationModel(
          id: message.messageId ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          type: message.data['type'] ?? '',
          status: 'unread',
          creatorId: message.data['senderId'] ?? '',
          receiverId: userId,
          timestamp: DateTime.now(),
        );

        await notificationProviderNotifier.showLocalNotification(notification);
        await notificationProviderNotifier.fetchNotifications(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final locale = ref.watch(currentLocaleProvider);
    final asyncAuth = ref.watch(authStateChangesProvider);

    return MaterialApp(
        title: 'Back in 249',
        locale: locale,
        navigatorKey: RootKey.navigatorKey,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en', ''),
          Locale('ar', ''),
        ],
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        home: asyncAuth.when(
          loading: () => _buildLoadingScreen(context),
          error: (e, st) => Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Authentication Error', style: TextStyle(fontSize: 18)),
                  Text('$e', style: TextStyle(fontSize: 14, color: Colors.red)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(authStateChangesProvider);
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (user) {
            if (user == null) {
              return FutureBuilder(
                  future: _hasSeenWelcomePage(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildLoadingScreen(context);
                    }
                    return snapshot.data == true
                        ? const AuthPage()
                        : const WelcomeScreen();
                  });
            }

            return FutureBuilder<bool>(
                future: _shouldShowSuggestions(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingScreen(context);
                  }
                  return snapshot.data == true
                      ? UserSuggestionsPage(
                          onComplete: () => _completeSuggestions(user.uid),
                          isComplete: false,
                        )
                      : const Home();
                });
          },
        ));
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LoadingIndicator(),
              const SizedBox(height: 20),
              Text('Initializing app...'),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _shouldShowSuggestions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasCompletedSuggestions =
          prefs.getBool('completedSuggestions_$userId') ?? false;

      if (hasCompletedSuggestions) return false;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      final followingCount =
          (userDoc.data()?['following'] as List?)?.length ?? 0;

      return followingCount < 5;
    } catch (e) {
      debugPrint('Error checking suggestions: $e');
      return false;
    }
  }

  Future<void> _completeSuggestions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('completedSuggestions_$userId', true);
    } catch (e) {
      debugPrint('Error completing suggestions: $e');
    }
  }

  Future<bool> _hasSeenWelcomePage() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool('seenWelcomePage') ?? false;
    } catch (e) {
      debugPrint('Error checking welcome page: $e');
      return false;
    }
  }
}

// Updated background message handler with better Hive initialization
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Hive for background (mobile only)
  if (!kIsWeb) {
    try {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      Hive.init(appDocumentDir.path);
      await DatabaseHelper.init();
    } catch (e) {
      debugPrint('Hive initialization failed in background: $e');
    }
  }

  // Initialize local notifications (mobile only)
  if (!kIsWeb) {
    await NotificationsServices.createNotificationChannels();
  }

  // Show the notification
  final notification = message.notification;
  if (notification != null && !kIsWeb) {
    String channelId = NotificationsServices.defaultChannel.id;
    String channelName = NotificationsServices.defaultChannel.name;

    if (message.data['type'] == 'follow_request') {
      channelId = NotificationsServices.followRequestChannel.id;
      channelName = NotificationsServices.followRequestChannel.name;
    } else if (message.data['type'] == 'reaction') {
      channelId = NotificationsServices.reactionChannel.id;
      channelName = NotificationsServices.reactionChannel.name;
    }

    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Notification channel',
      importance: Importance.max,
      priority: Priority.high,
    );

    final NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    final FlutterLocalNotificationsPlugin notificationsPlugin =
        FlutterLocalNotificationsPlugin();

    await notificationsPlugin.show(
      message.hashCode,
      notification.title,
      notification.body,
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }

  // Save to pending notifications if needed
  if (message.data['receiverId'] != null) {
    await FirebaseFirestore.instance.collection('pending_notifications').add({
      'message': message.data,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': message.data['receiverId'],
    });
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart'
//     show TargetPlatform, defaultTargetPlatform, kIsWeb;
// import 'dart:async' show Future;
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_app_check/firebase_app_check.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:hive_flutter/hive_flutter.dart'; // Add this import
// import 'package:path_provider/path_provider.dart'; // Add this import
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';

// import '../l10n/app_localizations.dart';
// import 'firebase_options.dart';
// import 'helpers/database_helper.dart';
// import 'models/notification.dart';
// import 'models/post.dart';
// import 'pages/user_suggestions_page.dart';
// import 'pages/auth_page.dart';
// import 'pages/home.dart';
// import 'pages/welcome_page.dart';
// import 'providers/auth_provider.dart';
// import 'providers/language_provider.dart';
// import 'providers/notification_provider.dart';
// import 'providers/notifications_channels.dart';
// import 'providers/post_provider.dart';
// import 'providers/theme_provider.dart';
// import 'services/images_preloader.dart';
// import 'services/posts_preloader.dart';
// import 'utils/theme.dart';
// import 'widgets/loading.dart';

// final initialPostsProvider = FutureProvider<List<PostModel>>((ref) async {
//   // PostPreloader.loadPublicPosts() is the perfect place for this initial, one-time fetch
//   return await PostPreloader.loadPublicPosts();
// });

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   try {
//     // Initialize Hive first
//     await _initializeHive();

//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );

// // runFullMigration();
//     // Initialize DatabaseHelper after Hive

//     await DatabaseHelper.init();

//     // Initialize App Check with proper error handling
//     await _initializeAppCheck();
//     await FirebaseMessaging.instance.setAutoInitEnabled(true);
//     await NotificationsServices.initialize();
//     // Set background message handler
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//     await NotificationsServices.createNotificationChannels();
//     // Initialize ads only for mobile platforms (with proper web check)
//     await _initializeAds();
//     NotificationsServices.requestNotificationPermission();

//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

//     runApp(
//       ProviderScope(
//         child: MyApp(),
//       ),
//     );
//   } catch (error) {
//     // Fallback: run app without some features
//     runApp(ProviderScope(child: MyApp()));
//   }
// }

// // Add Hive initialization function
// Future<void> _initializeHive() async {
//   try {
//     if (kIsWeb) {
//       // For web platform
//       await Hive.initFlutter();
//     } else {
//       // For mobile/desktop platforms
//       final appDocumentDir = await getApplicationDocumentsDirectory();
//       Hive.init(appDocumentDir.path);
//     }
//   } catch (e) {
//     // Fallback: try initFlutter for all platforms
//     await Hive.initFlutter();
//   }
// }

// Future<void> _initializeAppCheck() async {
//   try {
//     if (kIsWeb) {
//       // Web platform
//       await FirebaseAppCheck.instance.activate(
//         webProvider:
//             ReCaptchaV3Provider('6LfcBIUrAAAAAPUkpCDbpPjfceq5R1yIIDV1gHMX'),
//       );
//     } else {
//       // Mobile platforms - use safe platform detection
//       final platform = await _getSafePlatform();
//       if (platform == 'android') {
//         await FirebaseAppCheck.instance.activate(
//           androidProvider: AndroidProvider.playIntegrity,
//         );
//       } else if (platform == 'ios') {
//         // Add iOS provider if needed
//         await FirebaseAppCheck.instance.activate(
//           appleProvider: AppleProvider.appAttest,
//         );
//       }
//     }
//   } catch (e) {
//     // Continue without App Check
//   }
// }

// Future<void> _initializeAds() async {
//   try {
//     // Safe platform detection for ads
//     if (kIsWeb) {
//       return; // No ads on web
//     }

//     final platform = await _getSafePlatform();
//     if (platform == 'android' || platform == 'ios') {
//       await MobileAds.instance.initialize();
//     }
//   } catch (e) {
//     rethrow;
//   }
// }

// Future<String> _getSafePlatform() async {
//   if (kIsWeb) {
//     return 'web';
//   }

//   // Simple platform detection without using Platform class directly
//   try {
//     // Use defaultTargetPlatform for safe platform detection
//     switch (defaultTargetPlatform) {
//       case TargetPlatform.android:
//         return 'android';
//       case TargetPlatform.iOS:
//         return 'ios';
//       case TargetPlatform.macOS:
//         return 'macos';
//       case TargetPlatform.windows:
//         return 'windows';
//       case TargetPlatform.linux:
//         return 'linux';
//       case TargetPlatform.fuchsia:
//         return 'fuchsia';
//     }
//   } catch (e) {
//     return 'unknown';
//   }
// }

// final initialUserProvider = Provider<User?>(
//   (ref) => null,
// );

// final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
//   return DatabaseHelper();
// });

// class MyApp extends ConsumerStatefulWidget {
//   const MyApp({super.key});

//   @override
//   ConsumerState<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends ConsumerState<MyApp> {
//   final String status = 'Initializing...';

//   @override
//   void initState() {
//     super.initState();
//     _setupForegroundNotifications();
//     // _checkForPendingNotifications();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadInitialPosts(); // This will populate the cache
//     });
//   }

//   Future<void> _loadInitialPosts() async {
//     // We can use the result of initialPostsProvider here, or call the static method.
//     // Calling the static method directly ensures it runs regardless of the FutureProvider's state.
//     try {
//       final posts = await PostPreloader.loadPublicPosts();
//       if (posts.isNotEmpty) {
//         Future.microtask(() {
//           final cache = ref.read(publicPostsCacheProvider.notifier);
//           // 1. Update the cache with the preloaded posts
//           cache.updateCache(posts);
//         });
//       }
//     } catch (e) {
//       // Handle or log error
//     }
//   }

//   Future<void> _setupForegroundNotifications() async {
//     final userId = FirebaseAuth.instance.currentUser?.uid;
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
//       if (userId != null && userId == message.data['receiverId']) {
//         final notificationProviderNotifier =
//             ref.read(notificationProvider(userId).notifier);

//         final notification = NotificationModel(
//           id: message.messageId ??
//               DateTime.now().millisecondsSinceEpoch.toString(),
//           type: message.data['type'] ?? '',
//           status: 'unread',
//           creatorId: message.data['senderId'] ?? '',
//           receiverId: userId,
//           timestamp: DateTime.now(),
//         );

//         await notificationProviderNotifier.showLocalNotification(notification);
//         await notificationProviderNotifier.fetchNotifications(userId);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final themeState = ref.watch(themeProvider);
//     final locale = ref.watch(currentLocaleProvider);
//     final asyncAuth = ref.watch(authStateChangesProvider);
//     // final userState = ref.watch(userProvider);

//     return MaterialApp(
//         title: 'Back in 249',
//         locale: locale,
//         navigatorKey: RootKey.navigatorKey,
//         localizationsDelegates: const [
//           AppLocalizations.delegate,
//           GlobalMaterialLocalizations.delegate,
//           GlobalWidgetsLocalizations.delegate,
//           GlobalCupertinoLocalizations.delegate,
//         ],
//         supportedLocales: const [
//           Locale('en', ''),
//           Locale('ar', ''),
//         ],
//         theme: lightTheme,
//         darkTheme: darkTheme,
//         themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
//         debugShowCheckedModeBanner: false,
//         home: asyncAuth.when(
//           loading: () => _buildLoadingScreen(
//               context), // Show loading while Firebase checks local token
//           error: (e, st) =>
//               Scaffold(body: Center(child: Text('Auth Error: $e'))),
//           data: (user) {
//             // Auth is confirmed, now check the user's data status
//             if (user == null) {
//               // User is signed out. Go to Welcome/Auth flow.
//               return FutureBuilder(
//                   future: _hasSeenWelcomePage(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildLoadingScreen(context);
//                     }
//                     return snapshot.data == true
//                         ? const AuthPage()
//                         : const WelcomeScreen();
//                   });
//             }

//             return FutureBuilder<bool>(
//                 future: _shouldShowSuggestions(user.uid),
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return _buildLoadingScreen(context);
//                   }
//                   return snapshot.data == true
//                       ? UserSuggestionsPage(
//                           onComplete: () => _completeSuggestions(user.uid),
//                           isComplete: false,
//                         )
//                       : const Home();
//                 });
//           },
//         ));
//   }

//   Widget _buildLoadingScreen(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         body: Center(
//           child: LoadingIndicator(),
//         ),
//       ),
//     );
//   }

//   Future<bool> _shouldShowSuggestions(String userId) async {
//     final prefs = await SharedPreferences.getInstance();
//     final hasCompletedSuggestions =
//         prefs.getBool('completedSuggestions_$userId') ?? false;

//     // If already completed, don't show again
//     if (hasCompletedSuggestions) return false;

//     // Check how many people the user follows
//     final userDoc =
//         await FirebaseFirestore.instance.collection('users').doc(userId).get();

//     final followingCount = (userDoc.data()?['following'] as List?)?.length ?? 0;

//     // Show suggestions if user follows less than 5 people
//     return followingCount < 5;
//   }

//   Future<void> _completeSuggestions(String userId) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('completedSuggestions_$userId', true);
//   }

//   Future<bool> _hasSeenWelcomePage() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     return prefs.getBool('seenWelcomePage') ?? false;
//   }
// }

// // Create a top-level function for background handling (not inside any class)
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   // Initialize Firebase
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   // Initialize Hive
//   try {
//     if (kIsWeb) {
//       await Hive.initFlutter();
//     } else {
//       final appDocumentDir = await getApplicationDocumentsDirectory();
//       Hive.init(appDocumentDir.path);
//     }
//     await DatabaseHelper.init();
//   } catch (e) {
//     debugPrint('Hive initialization failed in background: $e');
//   }

//   // Initialize local notifications with the same channels
//   await NotificationsServices.createNotificationChannels();

//   // Show the notification using the same logic as foreground
//   final notification = message.notification;
//   if (notification != null) {
//     // Determine which channel to use based on message data
//     String channelId = NotificationsServices.defaultChannel.id;
//     String channelName = NotificationsServices.defaultChannel.name;

//     if (message.data['type'] == 'follow_request') {
//       channelId = NotificationsServices.followRequestChannel.id;
//       channelName = NotificationsServices.followRequestChannel.name;
//     } else if (message.data['type'] == 'reaction') {
//       channelId = NotificationsServices.reactionChannel.id;
//       channelName = NotificationsServices.reactionChannel.name;
//     }

//     final AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//       channelId,
//       channelName,
//       channelDescription: 'Notification channel',
//       importance: Importance.max,
//       priority: Priority.high,
//     );

//     final NotificationDetails platformChannelSpecifics =
//         NotificationDetails(android: androidPlatformChannelSpecifics);

//     final FlutterLocalNotificationsPlugin notificationsPlugin =
//         FlutterLocalNotificationsPlugin();

//     await notificationsPlugin.show(
//       message.hashCode,
//       notification.title,
//       notification.body,
//       platformChannelSpecifics,
//       payload: message.data.toString(),
//     );
//   }

//   // Save to pending notifications if needed
//   if (message.data['receiverId'] != null) {
//     await FirebaseFirestore.instance.collection('pending_notifications').add({
//       'message': message.data,
//       'timestamp': FieldValue.serverTimestamp(),
//       'userId': message.data['receiverId'],
//     });
//   }
// }
