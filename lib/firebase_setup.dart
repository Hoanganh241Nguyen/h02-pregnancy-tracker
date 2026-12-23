import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Must be a top-level function so FCM can run it in a background isolate.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Firebase wiring: Analytics, Crashlytics, Remote Config and Cloud Messaging.
///
/// Everything is best-effort. If Firebase cannot start (no config for the
/// platform, no Play services), the app keeps working offline as before.
/// Never send pregnancy, health, photo or profile data in events.
class AppFirebase {
  AppFirebase._();

  static bool ready = false;

  /// Bumped whenever new Remote Config values are activated, so widgets that
  /// read them (ads) can re-check without a restart.
  static final ValueNotifier<int> remoteVersion = ValueNotifier(0);

  /// Default Remote Config values; keys added here can be changed from the
  /// Firebase console without a new release.
  static final Map<String, Object> remoteDefaults = {};

  static Future<void> init() async {
    try {
      await Firebase.initializeApp().timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('[firebase] not available: $e');
      return;
    }
    ready = true;

    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      crashlytics.recordFlutterFatalError(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Network work runs after the first frame instead of delaying startup.
    unawaited(_afterStart());
  }

  static Future<void> _afterStart() async {
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval:
            kDebugMode ? const Duration(minutes: 5) : const Duration(hours: 12),
      ));
      await rc.setDefaults(remoteDefaults);
      if (await rc.fetchAndActivate()) remoteVersion.value++;
      // Real-time updates: console changes reach open apps within minutes.
      rc.onConfigUpdated.listen((_) async {
        if (await rc.activate()) remoteVersion.value++;
      }, onError: (Object e) => debugPrint('[firebase] rc update: $e'));
    } catch (e) {
      debugPrint('[firebase] remote config: $e');
    }
    try {
      await FirebaseAnalytics.instance.logAppOpen();
    } catch (e) {
      debugPrint('[firebase] analytics: $e');
    }
    try {
      // FID registration (register/onRegistered) is opt-in on Android and
      // disables the token API; the token is still the default FCM target.
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (kDebugMode) debugPrint('[firebase] FCM token: $token');
    } catch (e) {
      debugPrint('[firebase] messaging: $e');
    }
  }

  static bool remoteBool(String key) {
    if (!ready) return (remoteDefaults[key] as bool?) ?? false;
    return FirebaseRemoteConfig.instance.getBool(key);
  }

  static int remoteInt(String key) {
    if (!ready) return (remoteDefaults[key] as int?) ?? 0;
    return FirebaseRemoteConfig.instance.getInt(key);
  }

  static String remoteString(String key) {
    if (!ready) return (remoteDefaults[key] as String?) ?? '';
    return FirebaseRemoteConfig.instance.getString(key);
  }

  /// Logs a product event. Keep parameters free of personal or health data.
  static Future<void> logEvent(String name,
      [Map<String, Object>? parameters]) async {
    if (!ready) return;
    try {
      await FirebaseAnalytics.instance
          .logEvent(name: name, parameters: parameters);
    } catch (_) {}
  }
}
