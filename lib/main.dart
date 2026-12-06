import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'analytics/analytics_service.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';

/// Starts Firebase Analytics; falls back to Noop so the app always runs.
Future<AnalyticsService> _initAnalytics() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseAnalyticsService();
  } catch (e) {
    debugPrint('Firebase init failed, analytics disabled: $e');
    return const NoopAnalyticsService();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = await _initAnalytics();
  final appState = AppState(analytics: analytics);
  await appState.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  WidgetsBinding.instance.deferFirstFrame();
  runApp(TodoquestApp(appState: appState, firstFrameDeferred: true));
}
