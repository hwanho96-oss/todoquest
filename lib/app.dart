import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'analytics/analytics_service.dart';
import 'core/app_scroll_behavior.dart';
import 'l10n/app_localizations.dart';
import 'screens/character/character_screen.dart';
import 'screens/create/bundle_create_screen.dart';
import 'screens/create/create_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/my_home/my_home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/social/social_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'state/app_state.dart';
import 'theme/app_colors.dart';
import 'theme/app_durations.dart';
import 'theme/app_text_styles.dart';
import 'theme/art_assets.dart';
import 'theme/background_palette.dart';
import 'widgets/main_shell.dart';
import 'widgets/mobile_frame.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/social',
                builder: (context, state) => const SocialScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-home',
                builder: (context, state) => const MyHomeScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/character',
        builder: (context, state) => const CharacterScreen(),
      ),
      GoRoute(
        path: '/create',
        builder: (context, state) => const CreateScreen(),
        routes: [
          GoRoute(
            path: 'bundle',
            builder: (context, state) => const BundleCreateScreen(),
          ),
        ],
      ),
    ],
  );
}

Color _onAccent(Set<WidgetState> states, BackgroundPalette palette) =>
    states.contains(WidgetState.selected)
    ? palette.accentText
    : palette.textPrimary;

ButtonStyle _pickerButtonStyle(BackgroundPalette palette) =>
    TextButton.styleFrom(foregroundColor: palette.textPrimary);

TimePickerThemeData _timePickerTheme(BackgroundPalette palette) {
  return TimePickerThemeData(
    backgroundColor: palette.screenBg,
    hourMinuteColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.accent
          : palette.inputBg,
    ),
    hourMinuteTextColor: WidgetStateColor.resolveWith(
      (states) => _onAccent(states, palette),
    ),
    dayPeriodColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.accent
          : AppColors.transparent,
    ),
    dayPeriodTextColor: WidgetStateColor.resolveWith(
      (states) => _onAccent(states, palette),
    ),
    dayPeriodBorderSide: BorderSide(color: palette.fieldBorder),
    dialBackgroundColor: palette.inputBg,
    dialHandColor: palette.accent,
    dialTextColor: WidgetStateColor.resolveWith(
      (states) => _onAccent(states, palette),
    ),
    entryModeIconColor: palette.textPrimary,
    helpTextStyle: TextStyle(color: palette.textPrimary),
    cancelButtonStyle: _pickerButtonStyle(palette),
    confirmButtonStyle: _pickerButtonStyle(palette),
  );
}

class TodoquestApp extends StatefulWidget {
  const TodoquestApp({
    super.key,
    required this.appState,
    this.firstFrameDeferred = false,
  });

  final AppState appState;

  /// True when the caller ran `deferFirstFrame()`; the app then releases the
  /// first frame after startup images are precached (or time out).
  final bool firstFrameDeferred;

  @override
  State<TodoquestApp> createState() => _TodoquestAppState();
}

class _TodoquestAppState extends State<TodoquestApp> {
  late final GoRouter _router = createRouter();
  bool _precacheStarted = false;
  bool _firstFrameAllowed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted || !widget.firstFrameDeferred) return;
    _precacheStarted = true;
    _precacheStartupImages();
  }

  Future<void> _precacheAll(List<String> paths) {
    return Future.wait(
      paths.map(
        (path) => precacheImage(
          AssetImage(path),
          context,
          onError: (error, stackTrace) {},
        ),
      ),
    );
  }

  Future<void> _precacheStartupImages() async {
    final paletteId = widget.appState.palette.id;
    final critical = ArtAssets.criticalStartupImages(
      paletteId.isEmpty ? ArtAssets.defaultBackgroundId : paletteId,
      widget.appState.islandId,
    );
    try {
      await _precacheAll(
        critical,
      ).timeout(AppDurations.startupPrecacheTimeout);
    } catch (_) {
      // Timeout: show whatever has loaded rather than block startup.
    }
    _allowFirstFrame();
    if (!mounted) return;
    unawaited(_precacheAll(ArtAssets.deferredStartupImages()));
  }

  void _allowFirstFrame() {
    if (_firstFrameAllowed) return;
    _firstFrameAllowed = true;
    WidgetsBinding.instance.allowFirstFrame();
  }

  @override
  Widget build(BuildContext context) {
    return Provider<AnalyticsService>.value(
      value: widget.appState.analytics,
      child: ChangeNotifierProvider<AppState>.value(
        value: widget.appState,
        child: Consumer<AppState>(
          builder: (context, state, _) {
            final palette = state.palette;

            final brightness = palette.isLight
                ? Brightness.light
                : Brightness.dark;
            final baseTextTheme = ThemeData(
              brightness: brightness,
              useMaterial3: true,
            ).textTheme;

            return MaterialApp.router(
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appName,
              scrollBehavior: const AppScrollBehavior(),
              theme: ThemeData(
                useMaterial3: true,
                brightness: brightness,
                scaffoldBackgroundColor: palette.screenBg,
                textTheme: GoogleFonts.notoSansKrTextTheme(baseTextTheme),
                fontFamily: GoogleFonts.notoSansKr().fontFamily,
                colorScheme: ColorScheme(
                  brightness: brightness,
                  primary: palette.buttonBg,
                  onPrimary: palette.buttonText,
                  secondary: palette.fieldBg,
                  onSecondary: palette.textPrimary,
                  surface: palette.screenBg,
                  onSurface: palette.textPrimary,
                  error: AppColors.ink,
                  onError: AppColors.white,
                ),
                navigationBarTheme: NavigationBarThemeData(
                  backgroundColor: palette.screenBg,
                  indicatorColor: palette.fieldBg,
                  labelTextStyle: WidgetStateProperty.resolveWith((states) {
                    final selected = states.contains(WidgetState.selected);
                    return GoogleFonts.notoSansKr(
                      color: selected
                          ? palette.textPrimary
                          : palette.textSecondary,
                      fontSize: AppTextStyles.navBarLabelFontSize,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    );
                  }),
                ),
                timePickerTheme: _timePickerTheme(palette),
              ),
              locale: state.localeCode == null
                  ? null
                  : Locale(state.localeCode!),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (context, child) {
                return MobileFrame(child: child ?? const SizedBox.shrink());
              },
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
