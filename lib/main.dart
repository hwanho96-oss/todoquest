import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'analytics/analytics_service.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';

/// Starts Firebase Analytics in the background; on failure events are dropped.
Future<void> _initAnalytics(QueuedAnalyticsService analytics) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    analytics.attach(FirebaseAnalyticsService());
  } catch (e) {
    debugPrint('Firebase init failed, analytics disabled: $e');
    analytics.discard();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = QueuedAnalyticsService();
  unawaited(_initAnalytics(analytics));

  final appState = AppState(analytics: analytics);
  await appState.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  WidgetsBinding.instance.deferFirstFrame();
  runApp(TodoquestApp(appState: appState, firstFrameDeferred: true));
}
