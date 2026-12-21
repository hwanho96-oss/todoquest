import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../../models/hero_weapon_kind.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/art_assets.dart';

/// Plays one hero attack and its impact effects.
///
/// The clock is an [AnimationController], so it pauses while the surrounding
/// [TickerMode] is disabled (another tab is showing).
class HeroAttackController extends ChangeNotifier {
  HeroAttackController({required TickerProvider vsync, this.onImpact}) {
    _clock = AnimationController(vsync: vsync)
      ..addListener(_onClock)
      ..addStatusListener(_onStatus);
  }

  /// Called once per attack at the impact moment: sword and staff when F3
  /// starts, bow when the arrow arrives.
  VoidCallback? onImpact;

  late final AnimationController _clock;

  bool _attacking = false;
  bool _impactSent = false;
  HeroWeaponKind _weapon = HeroWeaponKind.sword;

  /// True while an attack sheet is playing.
  bool get isAttacking => _attacking;

  HeroWeaponKind get weapon => _weapon;

  /// Time since the current attack started.
  Duration get elapsed => Duration(
    microseconds: (_clock.value * (_clock.duration?.inMicroseconds ?? 0))
        .round(),
  );

  static List<Duration> frameDurations(HeroWeaponKind weapon) {
    switch (weapon) {
      case HeroWeaponKind.sword:
        return AppDurations.heroAttackSwordFrames;
      case HeroWeaponKind.staff:
        return AppDurations.heroAttackStaffFrames;
      case HeroWeaponKind.bow:
        return AppDurations.heroAttackBowFrames;
    }
  }

  static Duration totalDuration(HeroWeaponKind weapon) {
    return frameDurations(weapon).fold(Duration.zero, (sum, d) => sum + d);
  }

  /// Male attack sheet. No gender setting exists yet.
  static String attackSheet(HeroWeaponKind weapon) {
    switch (weapon) {
      case HeroWeaponKind.sword:
        return ArtAssets.heroAttackSwordMale;
      case HeroWeaponKind.staff:
        return ArtAssets.heroAttackStaffMale;
      case HeroWeaponKind.bow:
        return ArtAssets.heroAttackBowMale;
    }
  }

  static String vfxSheet(HeroWeaponKind weapon) {
    switch (weapon) {
      case HeroWeaponKind.sword:
        return ArtAssets.vfxSwordSlashSheet;
      case HeroWeaponKind.staff:
        return ArtAssets.vfxStaffSlamSheet;
      case HeroWeaponKind.bow:
        return ArtAssets.vfxBowHitSheet;
    }
  }

  /// 1-based frame where the weapon's impact begins.
  static int impactFrame(HeroWeaponKind weapon) {
    switch (weapon) {
      case HeroWeaponKind.sword:
        return AppSpacing.swordImpactFrame;
      case HeroWeaponKind.staff:
        return AppSpacing.staffImpactFrame;
      case HeroWeaponKind.bow:
        return AppSpacing.bowImpactFrame;
    }
  }

  /// Time from attack start until [frame] (1-based) begins.
  static Duration frameStart(HeroWeaponKind weapon, int frame) {
    var sum = Duration.zero;
    final durations = frameDurations(weapon);
    for (var i = 0; i < frame - 1 && i < durations.length; i++) {
      sum += durations[i];
    }
    return sum;
  }

  /// Moment the damage lands. The bow waits for the arrow to arrive.
  static Duration impactMoment(HeroWeaponKind weapon) {
    final start = frameStart(weapon, impactFrame(weapon));
    if (weapon == HeroWeaponKind.bow) {
      return start + AppDurations.bowArrowFlightDuration;
    }
    return start;
  }

  /// Starts an attack from F1. Calling it again restarts from the beginning.
  void start(HeroWeaponKind weapon) {
    _weapon = weapon;
    _attacking = true;
    _impactSent = false;
    _clock.duration = totalDuration(weapon);
    _clock.forward(from: 0);
    notifyListeners();
  }

  /// 0-based attack frame for the current time.
  int get frameIndex {
    final durations = frameDurations(_weapon);
    var end = Duration.zero;
    for (var i = 0; i < durations.length; i++) {
      end += durations[i];
      if (elapsed < end) return i;
    }
    return durations.length - 1;
  }

  /// Time when the VFX starts: impact for sword and staff, arrow arrival for bow.
  Duration get vfxStart => impactMoment(_weapon);

  /// 0-based VFX frame, or null when the VFX is not showing.
  int? get vfxFrame {
    if (!_attacking) return null;
    final since = elapsed - vfxStart;
    if (since.isNegative) return null;
    final frame =
        since.inMicroseconds ~/ AppDurations.vfxFrameDuration.inMicroseconds;
    if (frame >= AppSpacing.vfxFrameCount) return null;
    return frame;
  }

  Duration get _arrowLaunch =>
      frameStart(HeroWeaponKind.bow, AppSpacing.bowImpactFrame);

  /// True while the bow arrow is in flight.
  bool get arrowVisible {
    if (!_attacking || _weapon != HeroWeaponKind.bow) return false;
    final time = elapsed;
    return time >= _arrowLaunch &&
        time < _arrowLaunch + AppDurations.bowArrowFlightDuration;
  }

  /// Source pixels the arrow has moved right from its launch point.
  double get arrowOffset {
    final since = elapsed - _arrowLaunch;
    final flight = AppDurations.bowArrowFlightDuration.inMicroseconds;
    final progress = (since.inMicroseconds / flight).clamp(0.0, 1.0);
    return (AppSpacing.bowArrowFlightDistance * progress).roundToDouble();
  }

  void _onClock() {
    if (!_attacking) return;
    if (!_impactSent && elapsed >= impactMoment(_weapon)) {
      _impactSent = true;
      onImpact?.call();
    }
    notifyListeners();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_attacking) return;
    _attacking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }
}
