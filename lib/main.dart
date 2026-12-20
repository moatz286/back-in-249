import 'package:back_in_249/core/widgets/connectivity_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'dart:async' show Completer, Future, StreamSubscription;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/core/config/firebase_options.dart';
import 'package:back_in_249/data/local/database_helper.dart';
import 'package:back_in_249/core/config/hive_config.dart';
import 'package:back_in_249/models/notification.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/profile/pages/user_suggestions_page.dart';
import 'package:back_in_249/features/auth/pages/auth_page.dart';
import 'package:back_in_249/features/auth/pages/verify_email_page.dart';
import 'package:back_in_249/features/auth/services/email_verification.dart';
import 'package:back_in_249/features/auth/widgets/email_reminder_banner.dart';
import 'package:back_in_249/core/navigation/home.dart';
import 'package:back_in_249/features/auth/pages/welcome_page.dart';
import 'package:back_in_249/features/auth/providers/auth_provider.dart';
import 'package:back_in_249/core/localization/language_provider.dart';
import 'package:back_in_249/features/notifications/providers/notification_provider.dart';
import 'package:back_in_249/features/notifications/services/notifications_channels.dart';
import 'package:back_in_249/features/feed/providers/suggested_posts_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/features/auth/providers/user_provider.dart';
import 'package:back_in_249/features/feed/services/images_preloader.dart';
import 'package:back_in_249/features/feed/services/posts_preloader.dart';
import 'package:back_in_249/core/theme/theme.dart';
import 'package:back_in_249/core/widgets/loading.dart';
import 'package:back_in_249/core/widgets/sudan_wallpaper.dart';
import 'package:back_in_249/core/widgets/sudan_quotes.dart';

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

    // Crash reporting (mobile only; the plugin has no web support). Release
    // builds only, so debugging sessions don't pollute the dashboard.
    if (!kIsWeb && !kDebugMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }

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
  } catch (error, stack) {
    debugPrint('App initialization failed: $error');
    if (!kIsWeb && !kDebugMode) {
      try {
        await FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      } catch (_) {}
    }
    // Fallback: run app without some features but with proper error handling
    runApp(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                'Something went wrong while starting the app.\nPlease close it and open it again.',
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
    debugPrint('Hive initialization failed: $e');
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
          providerAndroid: const AndroidPlayIntegrityProvider(),
        );
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await FirebaseAppCheck.instance.activate(
          providerApple: const AppleAppAttestProvider(),
        );
      }
    }
  } catch (e) {
    // Continue without App Check
    debugPrint('App Check initialization failed: $e');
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
      // Ask for consent first where the law requires it (EEA/UK); the form is
      // configured in the AdMob console and is a no-op elsewhere. A timeout
      // keeps a slow network from delaying app start.
      await _requestAdConsent().timeout(const Duration(seconds: 8),
          onTimeout: () => debugPrint('Ad consent check timed out'));
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
      }
    }
  } catch (e) {
    // Continue without ads
    debugPrint('Ads initialization failed: $e');
  }
}

Future<void> _requestAdConsent() async {
  final done = Completer<void>();
  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) debugPrint('Consent form error: ${error.message}');
      });
      if (!done.isCompleted) done.complete();
    },
    (error) {
      debugPrint('Consent info error: ${error.message}');
      if (!done.isCompleted) done.complete();
    },
  );
  await done.future;
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  // Keeps ONE loading screen (animation + quote) alive across the auth check,
  // welcome-page check and suggestions check instead of rebuilding it each time.
  final GlobalKey _loadingScreenKey = GlobalKey();

  final String status = 'Initializing...';
  StreamSubscription<RemoteMessage>? _onMessageSubscription;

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

    _onMessageSubscription =
        FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (!mounted) return;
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
  void dispose() {
    _onMessageSubscription?.cancel();
    super.dispose();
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
        // Respect the system font size, but cap it so fixed-size chrome (tab
        // bar, cards, carousels) stays usable at the largest accessibility sizes.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(minScaleFactor: 0.9, maxScaleFactor: 1.4),
          ),
          // Pages without a teal AppBar (feed, search, add post, notifications)
          // sit on sand/ink, so the clock and battery must contrast with that.
          // AppBar pages keep the light-on-teal style Flutter gives them.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: Theme.of(context).brightness == Brightness.dark
                ? const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.light,
                    statusBarBrightness: Brightness.dark,
                  )
                : const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                  ),
            child: ConnectivityBanner(child: child ?? const SizedBox.shrink()),
          ),
        ),
        home: asyncAuth.when(
          loading: () => _buildLoadingScreen(context),
          error: (e, st) => Builder(
            builder: (ctx) {
              final l = AppLocalizations.of(ctx);
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l?.authError ?? 'Authentication error',
                          style: const TextStyle(fontSize: 18)),
                      Text('$e',
                          style:
                              const TextStyle(fontSize: 14, color: Colors.red)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(authStateChangesProvider);
                        },
                        child: Text(l?.retry ?? 'Retry'),
                      ),
                    ],
                  ),
                ),
              );
            },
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

            // New email accounts confirm their address first; reload() in
            // that page updates currentUser, not this stream's user.
            final current = ref.read(firebaseAuthProvider).currentUser ?? user;
            if (needsEmailVerification(current)) {
              return VerifyEmailPage(
                key: ValueKey('verify-${user.uid}'),
                onVerified: () => setState(() {}),
                onSignOut: () => ref.read(userProvider.notifier).signOut(ref),
              );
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
                      : EmailReminderBanner(
                          key: ValueKey('email-reminder-${user.uid}'),
                          onSignOut: () =>
                              ref.read(userProvider.notifier).signOut(ref),
                          child: const Home(),
                        );
                });
          },
        ));
  }

  Widget _buildLoadingScreen(BuildContext context) {
    // Built for MaterialApp's home from this State's context, which sits
    // above MaterialApp; the Builder gives a context that sees the app theme
    // (dark mode included).
    return KeyedSubtree(
      key: _loadingScreenKey,
      child: Builder(builder: _loadingScreen),
    );
  }

  Widget _loadingScreen(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: SudanWallpaper.backgroundOf(context),
      body: SudanWallpaper(
        animate: true,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LoadingIndicator(),
                const SizedBox(height: 28),
                RotatingSudanQuote(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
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

  // Nothing to show here: Android already displays an FCM message that carries
  // a `notification` payload while the app is in the background. Posting a
  // local copy as well made every push appear twice.

  // Save to pending notifications if needed
  if (message.data['receiverId'] != null) {
    await FirebaseFirestore.instance.collection('pending_notifications').add({
      'message': message.data,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': message.data['receiverId'],
    });
  }
}
