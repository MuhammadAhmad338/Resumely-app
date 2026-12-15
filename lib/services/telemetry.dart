import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../firebase_options.dart';

/// Firebase startup, Crashlytics and Analytics in one place.
///
/// Every method is safe to call when Firebase isn't configured for the
/// platform (currently iOS) or failed to start: it then does nothing.
class Telemetry {
  static bool _ready = false;
  static bool get ready => _ready;

  /// Starts Firebase and installs crash handlers. Never throws.
  static Future<void> init() async {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options == null) return;
    try {
      await Firebase.initializeApp(options: options);
      final crashlytics = FirebaseCrashlytics.instance;
      // Don't send crash reports from debug runs.
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
      FlutterError.onError = crashlytics.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return true;
      };
      _ready = true;
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
    }
  }

  /// Logs screen views automatically for named routes and dialogs.
  static List<NavigatorObserver> get navigatorObservers => _ready
      ? [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)]
      : const [];

  /// Logs an Analytics event. Parameter values must be String or num.
  static Future<void> log(String name, [Map<String, Object>? params]) async {
    if (!_ready) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (e) {
      debugPrint('Analytics event "$name" failed: $e');
    }
  }

  /// Reports a handled (non-fatal) error to Crashlytics.
  static Future<void> recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
  }) async {
    if (!_ready) return;
    try {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: reason,
      );
    } catch (_) {
      // Never let error reporting break the app.
    }
  }
}
