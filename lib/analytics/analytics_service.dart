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

/// Buffers events until a real sink is [attach]ed, then forwards in order.
///
/// Lets the app start before Firebase finishes initializing.
class QueuedAnalyticsService extends AnalyticsService {
  QueuedAnalyticsService();

  /// Events kept in memory before [attach]; later ones are dropped.
  static const int maxQueued = 50;

  AnalyticsService? _delegate;
  final List<void Function(AnalyticsService)> _queue = [];

  /// Number of events waiting for [attach] (for tests).
  int get queuedCount => _queue.length;

  /// Flushes the queue into [target] and delegates from now on. First call wins.
  void attach(AnalyticsService target) {
    if (_delegate != null) return;
    _delegate = target;
    for (final send in _queue) {
      send(target);
    }
    _queue.clear();
  }

  /// Firebase failed to start: drop the queue and behave like Noop.
  void discard() => attach(const NoopAnalyticsService());

  void _dispatch(void Function(AnalyticsService) send) {
    final delegate = _delegate;
    if (delegate != null) {
      send(delegate);
    } else if (_queue.length < maxQueued) {
      _queue.add(send);
    }
  }

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {
    _dispatch((s) => s.logEvent(name, params));
  }

  @override
  void logScreenView(String screenName) {
    _dispatch((s) => s.logScreenView(screenName));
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
