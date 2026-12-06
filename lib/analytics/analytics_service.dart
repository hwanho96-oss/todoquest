import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Single entry point for analytics. Screens never call Firebase directly.
abstract class AnalyticsService {
  const AnalyticsService();

  void logEvent(String name, [Map<String, Object> params = const {}]);

  /// Sends Firebase `screen_view` for [screenName].
  void logScreenView(String screenName);
}

/// Real Firebase Analytics sink. Failures are logged and never thrown.
class FirebaseAnalyticsService extends AnalyticsService {
  FirebaseAnalyticsService({FirebaseAnalytics? analytics})
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {
    unawaited(
      _analytics
          .logEvent(name: name, parameters: params)
          .catchError((Object e) => debugPrint('Analytics $name failed: $e')),
    );
  }

  @override
  void logScreenView(String screenName) {
    unawaited(
      _analytics
          .logScreenView(screenName: screenName)
          .catchError(
            (Object e) => debugPrint('Analytics screen $screenName failed: $e'),
          ),
    );
  }
}

/// Does nothing. Used in tests and when Firebase cannot start.
class NoopAnalyticsService extends AnalyticsService {
  const NoopAnalyticsService();

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {}

  @override
  void logScreenView(String screenName) {}
}
