import 'package:flutter/animation.dart';

/// Duration and curve tokens used across motion in the app.
abstract final class AppDurations {
  /// Refresh interval of the weapon shop countdown until midnight.
  static const Duration myHomeWeaponShopCountdownTick = Duration(seconds: 1);

  /// How long the pull pencil scribbles before the sheet expands.
  static const Duration pullToExpandSpinDuration = Duration(milliseconds: 400);

  /// Pull pencil side-to-side scribble (runs during [pullToExpandSpinDuration]).
  static const Duration pullPencilScribbleDuration = pullToExpandSpinDuration;

  /// Pull pencil fade-out after the scribble.
  static const Duration pullPencilFadeDuration = Duration(milliseconds: 160);

  /// Number of left-right strokes in one pencil scribble.
  static const int pullPencilScribbleCount = 3;

  /// Home task sheet auto expand (tap / pull release).
  static const Duration homeSheetExpandDuration = Duration(milliseconds: 2000);

  /// Wait after the sheet is fully open before it auto-closes (task overview
  /// after creating a task); excludes [homeSheetExpandDuration].
  static const Duration taskOverviewAutoClose = Duration(seconds: 3);

  /// Snap after releasing a handle drag (finger-follow part is not animated).
  static const Duration homeSheetDragSnapDuration = Duration(
    milliseconds: 1040,
  );

  /// Home task sheet collapse animation.
  static const Duration homeSheetCollapseDuration = Duration(milliseconds: 420);

  /// Curve applied while the home task sheet expands.
  static const Curve homeSheetExpandCurve = Curves.easeInOutCubic;

  /// Curve applied while the home task sheet collapses.
  static const Curve homeSheetCollapseCurve = Curves.easeInOutCubic;

  /// How long the page label stays visible after the last horizontal swipe.
  static const Duration pageLabelHideDelay = Duration(seconds: 2);

  /// How long page dots stay visible after the last horizontal swipe.
  static const Duration pageDotsHideDelay = Duration(seconds: 5);

  /// Fade duration when the page label disappears.
  static const Duration pageLabelFadeDuration = Duration(milliseconds: 700);

  /// Fade duration when page dots disappear.
  static const Duration pageDotsFadeDuration = Duration(milliseconds: 2500);

  /// Fade duration when page dots / label appear.
  static const Duration pageDotsAppearDuration = Duration(milliseconds: 180);

  /// Curve for page-dot / label fade-out.
  static const Curve pageDotsFadeCurve = Curves.easeOut;

  /// Curve for page-dots-only fade-out (label keeps [pageDotsFadeCurve]).
  static const Curve pageDotsOnlyFadeCurve = Curves.easeInOut;

  /// How long a speech bubble stays fully visible before fading out.
  static const Duration speechBubbleVisibleDuration = Duration(seconds: 7);

  /// Fade-out duration for speech bubbles.
  static const Duration speechBubbleFadeDuration = Duration(milliseconds: 500);

  /// Fade-in duration for speech bubbles.
  static const Duration speechBubbleAppearDuration = Duration(
    milliseconds: 150,
  );

  /// Party bounce jump (decaying ball bounces), one set.
  static const Duration partyBounceDuration = Duration(milliseconds: 1500);

  /// Landed pause between bounce sets (none after the last set).
  static const Duration partyBounceRestDuration = Duration(milliseconds: 500);

  /// Number of decaying bounces in a party jump set.
  static const int partyBounceCount = 3;

  /// Next bounce height = previous × this factor.
  static const double partyBounceHeightDecay = 0.35;

  /// How many bounce sets to play on task complete.
  static const int partyBounceRepeatOnComplete = 2;

  /// How many bounce sets to play on welcome greeting.
  static const int partyBounceRepeatOnWelcome = 1;

  /// Hold duration to enter island selection mode.
  static const Duration islandSelectHoldDuration = Duration(seconds: 3);

  /// Island scale animation when entering / leaving selection mode.
  static const Duration islandSelectScaleDuration = Duration(milliseconds: 250);

  /// Fade in / out for the island selection dim scrim.
  static const Duration islandSelectDimDuration = Duration(milliseconds: 220);

  /// PageView / chevron animateToPage duration in selection mode.
  static const Duration islandSlideDuration = Duration(milliseconds: 300);

  /// Done button bounce-in duration.
  static const Duration islandDoneBounceDuration = Duration(milliseconds: 500);

  /// Done button bounce-in curve (overshoot).
  static const Curve islandDoneBounceCurve = Curves.elasticOut;

  /// Done button hide (slide down + fade) duration.
  static const Duration islandDoneHideDuration = Duration(milliseconds: 200);

  /// One full horizontal loop of the near cloud layer.
  static const Duration cloudDriftDuration = Duration(seconds: 56);

  /// Far cloud drift is this multiple of [cloudDriftDuration] (slower).
  static const double cloudFarDurationFactor = 1.35;

  /// Island + party vertical bob period.
  static const Duration islandBobDuration = Duration(milliseconds: 3000);

  /// One island sheet frame (loops and one-shot events alike).
  static const Duration islandFrameDuration = Duration(milliseconds: 100);

  /// Gap range between penguin peek events.
  static const Duration islandRareEventMinInterval = Duration(seconds: 120);
  static const Duration islandRareEventMaxInterval = Duration(seconds: 180);

  /// Minimum gap between beach coconut drops.
  static const Duration islandCoconutMinInterval = Duration(seconds: 30);

  /// Maximum gap between beach coconut drops.
  static const Duration islandCoconutMaxInterval = Duration(seconds: 60);

  /// Chance that a coconut event drops one coconut (otherwise two).
  static const double islandCoconutSingleChance = 0.65;

  /// Coconut fall plays frames first…last of its 38-frame sheet, once.
  static const int islandCoconutFirstFrame = 1;
  static const int islandCoconutLastFrame = 37;

  /// The second coconut starts 0…this many frames after the first.
  static const int islandCoconutMaxExtraDelayFrames = 4;

  /// Gap range between woodpecker pecks.
  static const Duration islandPeckMinInterval = Duration(seconds: 2);
  static const Duration islandPeckMaxInterval = Duration(seconds: 5);

  /// Woodpecker peck frame sequences (8-frame sheet), 100ms per entry.
  static const List<int> islandPeck3Sequence = [0, 1, 2, 1, 2, 3, 4, 5, 6];
  static const List<int> islandPeck2Sequence = [0, 1, 2, 3, 4, 5, 6];

  /// Chance that a peck uses [islandPeck3Sequence] (else the 2-peck one).
  static const double islandPeck3Chance = 0.6;

  /// While not pecking, roll for a blink this often…
  static const Duration islandBlinkCheckInterval = Duration(seconds: 1);

  /// …with this chance, showing [islandBlinkFrame] for one frame.
  static const double islandBlinkChance = 0.3;
  static const int islandBlinkFrame = 7;

  /// Penguin peek plays frames 0…this of its 30-frame sheet, once.
  static const int islandPenguinLastFrame = 29;

  /// One wing-flap sprite frame.
  static const Duration dragonFrameDuration = Duration(milliseconds: 120);

  /// One blink frame of the hero idle sheet (10 frames per loop).
  static const Duration heroIdleFrame = Duration(milliseconds: 180);

  /// Sword attack frame durations, F1 through F6.
  static const List<Duration> heroAttackSwordFrames = [
    Duration(milliseconds: 100),
    Duration(milliseconds: 40),
    Duration(milliseconds: 110),
    Duration(milliseconds: 80),
    Duration(milliseconds: 130),
    Duration(milliseconds: 400),
  ];

  /// Staff attack frame durations, F1 through F6.
  static const List<Duration> heroAttackStaffFrames = [
    Duration(milliseconds: 120),
    Duration(milliseconds: 40),
    Duration(milliseconds: 130),
    Duration(milliseconds: 80),
    Duration(milliseconds: 120),
    Duration(milliseconds: 400),
  ];

  /// Bow attack frame durations, F1 through F6.
  static const List<Duration> heroAttackBowFrames = [
    Duration(milliseconds: 90),
    Duration(milliseconds: 70),
    Duration(milliseconds: 240),
    Duration(milliseconds: 110),
    Duration(milliseconds: 110),
    Duration(milliseconds: 400),
  ];

  /// One frame of a basic attack VFX sheet (f0 through f3).
  static const Duration vfxFrameDuration = Duration(milliseconds: 60);

  /// Beach skeleton idle frame time (2 frames).
  static const Duration beachSkeletonIdleFrame = Duration(milliseconds: 400);

  /// Ground minion idle frame time (2 frames).
  static const Duration minionGroundIdleFrame = Duration(milliseconds: 420);

  /// Flying minion idle frame time (4 frames).
  static const Duration minionFlyingIdleFrame = Duration(milliseconds: 210);

  /// Leader and sidekick idle frame time (8 frames).
  static const Duration leaderIdleFrame = Duration(milliseconds: 200);

  /// Monkey boss idle frame time (5 frames).
  static const Duration monkeyBossIdleFrame = Duration(milliseconds: 260);

  /// Crocodile, snake, and ice king boss idle frame time (10 frames).
  static const Duration longBossIdleFrame = Duration(milliseconds: 160);

  /// Beach monkey sidekick idle frame time (8 frames).
  static const Duration beachSidekickIdleFrame = Duration(milliseconds: 140);

  /// Beach monkey boss idle frame time (5 frames).
  static const Duration beachBossIdleFrame = Duration(milliseconds: 180);

  /// Monster turns white on a hit for about two short frames.
  static const Duration monsterHitFlash = Duration(milliseconds: 120);

  /// Monster idle animation pauses on a hit.
  static const Duration monsterHitStop = Duration(milliseconds: 60);

  /// Monster is pushed right and returns to its place.
  static const Duration monsterKnockback = Duration(milliseconds: 160);

  /// Whole island stage shakes and returns.
  static const Duration battleStageShake = Duration(milliseconds: 180);

  /// Defeated monster brightens, fades, and scatters light pieces.
  static const Duration monsterPurify = Duration(milliseconds: 900);

  /// Boss-cleared notice stays visible above the island.
  static const Duration bossClearedNotice = Duration(milliseconds: 2400);

  /// Time for the bow arrow to travel [AppSpacing.bowArrowFlightDistance].
  static const Duration bowArrowFlightDuration = Duration(milliseconds: 180);

  /// One parabolic flight across the sky.
  static const Duration dragonFlightDuration = Duration(seconds: 10);

  /// Curve for the flight progress along the arc.
  static const Curve dragonFlightCurve = Curves.linear;

  /// Minimum idle time between flights.
  static const Duration dragonAppearMinInterval = Duration(seconds: 60);

  /// Maximum idle time between flights.
  static const Duration dragonAppearMaxInterval = Duration(seconds: 60);

  /// First flight after opening home (shorter than the regular range).
  static const Duration dragonFirstAppearMinInterval = Duration(seconds: 10);

  /// Maximum wait before the first flight.
  static const Duration dragonFirstAppearMaxInterval = Duration(seconds: 10);

  /// Cloud puff burst at appear / disappear.
  static const Duration dragonPuffDuration = Duration(milliseconds: 550);

  /// Plus-menu bottom sheet slide in / out.
  static const Duration createMenuSheetDuration = Duration(milliseconds: 250);

  /// Date picker overlay fade / scale in and out.
  static const Duration appDatePickerDuration = Duration(milliseconds: 200);

  /// Curve for the date picker overlay fade / scale.
  static const Curve appDatePickerCurve = Curves.easeOut;

  /// Scroll to a newly added goal item card.
  static const Duration formScrollToItemDuration = Duration(milliseconds: 300);

  /// Curve for [formScrollToItemDuration].
  static const Curve formScrollToItemCurve = Curves.easeOut;

  /// Repaint interval of a running goal stopwatch label.
  static const Duration goalTimerTick = Duration(seconds: 1);

  /// One-shot pop of the swipe-delete X when deletion becomes armed.
  static const Duration swipeDeletePopDuration = Duration(milliseconds: 220);

  /// Curve of the swipe-delete X pop.
  static const Curve swipeDeletePopCurve = Curves.easeOutBack;

  /// Return of a task bar to its place after a swipe released before arming.
  static const Duration swipeDeleteSnapBackDuration = Duration(
    milliseconds: 200,
  );

  /// Slide-out and height collapse before a swiped task is deleted.
  static const Duration swipeDeleteRemoveDuration = Duration(milliseconds: 220);

  /// Max wait for startup image precache before the first frame is shown.
  static const Duration startupPrecacheTimeout = Duration(milliseconds: 800);

  /// My Home shop drawer slide up / down.
  static const Duration myHomeDrawerDuration = Duration(milliseconds: 280);

  /// Curve for the My Home shop drawer slide.
  static const Curve myHomeDrawerCurve = Curves.easeOutCubic;

  /// Idle time before the My Home character enters auto mode.
  static const Duration myHomeIdleAutoDelay = Duration(seconds: 5);

  /// Shortest wait between My Home auto actions.
  static const Duration myHomeAutoWaitMin = Duration(seconds: 2);

  /// Longest wait between My Home auto actions.
  static const Duration myHomeAutoWaitMax = Duration(seconds: 4);

  /// How long a My Home furniture interaction bubble stays visible.
  static const Duration myHomeInteractionBubble = Duration(seconds: 3);

  /// Shortest My Home character walk.
  static const Duration myHomeMoveMin = Duration(milliseconds: 350);

  /// Longest My Home character walk.
  static const Duration myHomeMoveMax = Duration(milliseconds: 1400);

  /// Update interval for My Home character movement.
  static const Duration myHomeMoveTick = Duration(milliseconds: 16);

  /// One hop cycle of the My Home character step bounce.
  static const Duration myHomeStepBounce = Duration(milliseconds: 280);

  /// Fade and scale duration of the My Home interaction bubble.
  static const Duration myHomeBubbleFade = Duration(milliseconds: 220);

  /// Time constant for the My Home camera to ease toward its follow target.
  static const Duration myHomeCameraFollowTime = Duration(milliseconds: 280);

  /// How long a random line stays visible after tapping the My Home character.
  static const Duration myHomeTapBubble = Duration(milliseconds: 2500);

  /// Landing drop after the My Home character is released from a carry.
  static const Duration myHomeCarryLanding = Duration(milliseconds: 180);

  /// Duration of the My Home wardrobe door opening or closing animation.
  static const Duration myHomeWardrobeDoor = Duration(milliseconds: 450);

  /// Delay between starting the wardrobe door animation and opening the drawer.
  static const Duration myHomeWardrobeDrawerDelay = Duration(milliseconds: 250);
}
