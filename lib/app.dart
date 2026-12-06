import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/app_scroll_behavior.dart';
import 'l10n/app_localizations.dart';
import 'screens/character/character_screen.dart';
import 'screens/create/bundle_create_screen.dart';
import 'screens/create/create_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'state/app_state.dart';
import 'theme/app_colors.dart';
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
                path: '/character',
                builder: (context, state) => const CharacterScreen(),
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
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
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

DatePickerThemeData _datePickerTheme(BackgroundPalette palette) {
  return DatePickerThemeData(
    backgroundColor: palette.screenBg,
    surfaceTintColor: AppColors.transparent,
    headerBackgroundColor: palette.screenBg,
    headerForegroundColor: palette.textPrimary,
    weekdayStyle: TextStyle(color: palette.textSecondary),
    dividerColor: palette.fieldBorder,
    dayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return palette.textSecondary;
      return _onAccent(states, palette);
    }),
    dayBackgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.accent
          : AppColors.transparent,
    ),
    todayForegroundColor: WidgetStateProperty.resolveWith(
      (states) => _onAccent(states, palette),
    ),
    todayBackgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.accent
          : AppColors.transparent,
    ),
    todayBorder: BorderSide(color: palette.accent),
    yearForegroundColor: WidgetStateProperty.resolveWith(
      (states) => _onAccent(states, palette),
    ),
    yearBackgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? palette.accent
          : AppColors.transparent,
    ),
    cancelButtonStyle: _pickerButtonStyle(palette),
    confirmButtonStyle: _pickerButtonStyle(palette),
  );
}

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
  const TodoquestApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<TodoquestApp> createState() => _TodoquestAppState();
}

class _TodoquestAppState extends State<TodoquestApp> {
  late final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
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
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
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
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  );
                }),
              ),
              datePickerTheme: _datePickerTheme(palette),
              timePickerTheme: _timePickerTheme(palette),
            ),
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
    );
  }
}
