import 'dart:ui' show Offset;

/// Spacing and sizing tokens used across the app shell.
///
/// Home layout factors are relative to the Figma frame (402 × 874).
/// Prefer these ratios over raw pixel widths in widgets.
abstract final class AppSpacing {
  /// Design frame width used for home layout ratios.
  static const double designWidth = 402;

  /// Design frame height used for home layout ratios.
  static const double designHeight = 874;

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;

  /// Task cards, tab bar, reward pill, name tag, chapter pill.
  static const double radiusCard = 20;

  /// Fullscreen sheet bottom corners (top remains 0).
  static const double radiusSheetBottom = 32;

  /// Handle bar and progress bar track.
  static const double radiusHandle = 3;

  /// Sheet gold progress pill (`30/200`).
  static const double radiusGoldPill = 14;

  /// Reward pill padding (top / right / bottom / left from spec).
  static const double rewardPillPaddingTop = 2;
  static const double rewardPillPaddingRight = 8;
  static const double rewardPillPaddingBottom = 2;
  static const double rewardPillPaddingLeft = 6;

  /// Gap between sparkle icon and `+N` in the reward pill.
  static const double rewardPillGap = 3;

  /// Sparkle icon size inside the reward pill.
  static const double rewardPillIconSize = 16;

  static const double navIconSize = 24;
  static const double navIconSizeSelected = 28;
  static const double headerIconSize = 20;
  static const double headerLogoHeight = 28;
  static const double checkIconSize = 22;

  /// Page indicator diameter in logical px (spec 8).
  static const double pageDotSize = 8;

  /// Inactive page-dot stroke width (INSIDE align).
  static const double pageDotStrokeWidth = 1.2;

  /// Gap between page dots in logical px (spec 8).
  static const double pageDotGap = 8;

  /// Panel handle bar height in logical px (spec 5).
  static const double handleHeight = 5;

  /// Extra hit padding around the handle bar (vertical).
  static const double handleHitPadding = 8;

  /// Collapsed handle width / design width (134 / 402).
  static const double handleCollapsedWidthFactor = 134 / designWidth;

  /// Expanded handle width / design width (177 / 402).
  static const double handleExpandedWidthFactor = 177 / designWidth;

  /// Incomplete task card width / design width (345 / 402).
  static const double cardWidthFactor = 345 / designWidth;

  /// Incomplete task card height / design height (68 / 874).
  static const double cardHeightFactor = 68 / designHeight;

  /// Check inset from card left edge (18 / 402).
  static const double cardCheckLeftFactor = 18 / designWidth;

  /// Gap between check and title (12 / 402).
  static const double cardCheckTitleGapFactor = 12 / designWidth;

  /// Right inset for reward pill area (approx 18 / 402, mirrors left).
  static const double cardRewardRightFactor = 18 / designWidth;

  /// Completed task card width / design width (350 / 402).
  static const double cardCompletedWidthFactor = 350 / designWidth;

  /// Completed task card height / design height (70 / 874).
  static const double cardCompletedHeightFactor = 70 / designHeight;

  /// Collapsed home cards vertical gap in design px (kept as ratio of height).
  static const double cardGapCollapsedFactor = 6 / designHeight;

  /// Expanded sheet cards vertical gap (16 / 874).
  static const double cardGapExpandedFactor = 16 / designHeight;

  /// Empty space under the second collapsed card (~4 / 874).
  static const double revolverBottomSlackFactor = 4 / designHeight;

  static const double _cardMaxHeightFactor =
      cardCompletedHeightFactor > cardHeightFactor
      ? cardCompletedHeightFactor
      : cardHeightFactor;
  static const double _cardMinHeightFactor =
      cardCompletedHeightFactor < cardHeightFactor
      ? cardCompletedHeightFactor
      : cardHeightFactor;

  /// Collapsed revolver viewport: tallest card pair + 1 gap + bottom slack,
  /// so any snap position shows two whole cards.
  static const double collapsedTaskListHeightFactor =
      2 * _cardMaxHeightFactor +
      cardGapCollapsedFactor +
      revolverBottomSlackFactor;

  /// Normalized |d| of the two fully-visible rest cards in the collapsed band.
  ///
  /// The top card's |d| is largest when it is the shortest card:
  /// 1 − card / viewport. Both rest cards stay flat (no tilt / fade).
  static const double revolverRestDistance =
      (collapsedTaskListHeightFactor - _cardMinHeightFactor) /
      collapsedTaskListHeightFactor;

  /// Max vertical scale drop at the viewport edge (e = 1).
  static const double revolverMaxScaleDrop = 0.28;

  /// Horizontal scale drop as a fraction of [revolverMaxScaleDrop].
  static const double revolverHorizontalScaleFactor = 0.35;

  /// Max X-axis tilt at the viewport edge, in radians.
  static const double revolverMaxTilt = 0.9;

  /// Perspective entry for revolver Matrix4 (setEntry 3, 2).
  static const double revolverPerspective = 0.002;

  /// Max opacity drop at the viewport edge (e = 1).
  static const double revolverMaxFade = 0.55;

  /// Mass for the collapsed revolver snap settle spring.
  static const double revolverSnapSpringMass = 0.5;

  /// Stiffness for the collapsed revolver snap settle spring.
  static const double revolverSnapSpringStiffness = 100;

  /// Damping ratio for the collapsed revolver snap settle spring.
  static const double revolverSnapSpringDampingRatio = 1.1;

  /// Progress track height in logical px (spec 6).
  static const double progressBarHeight = 6;

  /// Fullscreen sheet backdrop blur sigma (spec 24; tuned by eye toward 12).
  static const double sheetBlurSigma = 12;

  /// Pull-down distance (logical px) required to expand the task sheet.
  ///
  /// Lower than the raw finger travel under [BouncingScrollPhysics] resistance
  /// (≈48 overscroll ≈ 140px of finger drag).
  static const double pullToExpandThreshold = 48;

  /// Pull pencil icon size as a fraction of screen width (~28 / 402).
  static const double pullIconSize = 28 / designWidth;

  /// Pencil scale at the first pixel of pull (grows to 1 at the threshold).
  static const double pullIconMinScale = 0.8;

  /// Max pencil tilt while scribbling (radians).
  static const double pullPencilScribbleAngle = 0.35;

  /// Side-to-side scribble shift as a fraction of the icon size.
  static const double pullPencilScribbleShiftFactor = 0.18;

  /// Sheet content left inset (29 / 402).
  static const double sheetContentLeftFactor = 29 / designWidth;

  /// Gap below SafeArea before the sheet progress header (74 − 54).
  static const double sheetProgressTopSafeFactor =
      (74 - statusBarDesignHeight) / safeCanvasDesignHeight;

  /// Gap between progress header row and the track (~12 design px).
  static const double sheetProgressBarGap = 12;

  /// Sheet gold-pill sparkle size (13 × 14).
  static const double sheetGoldPillIconWidthFactor = 13 / designWidth;
  static const double sheetGoldPillIconHeightFactor = 14 / designHeight;

  /// Horizontal padding inside the sheet gold pill (~7).
  static const double sheetGoldPillPaddingH = 7;

  /// Gap between sparkle and gold text in the sheet pill (~6.3).
  static const double sheetGoldPillGap = 6.3;

  /// Gap between completed-section label and the divider line.
  static const double sheetSectionGap = 12;

  /// Quest check size (20 / 402).
  static const double checkSizeFactor = 20 / designWidth;

  /// Gap above page dots under collapsed cards (design 6px).
  static const double pageDotsTopGap = 6;

  /// Fixed line box for the page name under the dots (12px Noto Sans KR ≈ 17.4).
  static const double pageLabelHeight = 18;

  /// Reserved block under collapsed cards: top gap + dots + gap + page name.
  static const double pageDotsBlockHeight =
      pageDotsTopGap + pageDotSize + xs + pageLabelHeight;

  // --- Home element layout factors (left, top, width, height) ---

  static const double headerLeftFactor = 19 / designWidth;
  static const double headerTopFactor = 66 / designHeight;
  static const double headerWidthFactor = 364.3 / designWidth;
  static const double headerHeightFactor = 26 / designHeight;

  static const double handleCollapsedLeftFactor = 131 / designWidth;
  static const double handleCollapsedTopFactor = 108 / designHeight;
  static const double handleCollapsedHeightFactor = 5 / designHeight;

  /// Figma status-bar height included in cyan frame Y coordinates.
  static const double statusBarDesignHeight = 54;

  /// HomeScene sits below SafeArea, so content maps to design y 54…874.
  static const double safeCanvasDesignHeight =
      designHeight - statusBarDesignHeight;

  /// Convert a cyan-frame Y (includes status bar) to a SafeArea-canvas factor.
  static double safeTopFactor(double cyanY) =>
      (cyanY - statusBarDesignHeight) / safeCanvasDesignHeight;

  /// Height factor relative to the SafeArea canvas (not full 874 frame).
  static double safeHeightFactor(double cyanH) =>
      cyanH / safeCanvasDesignHeight;

  static const double chapterLeftFactor = 124 / designWidth;
  static const double chapterTopFactor = 346 / designHeight;
  static const double chapterTopSafeFactor =
      (346 - statusBarDesignHeight) / safeCanvasDesignHeight;
  static const double chapterWidthFactor = 154 / designWidth;
  static const double chapterHeightFactor = 30.75 / designHeight;
  static const double chapterHeightSafeFactor = 30.75 / safeCanvasDesignHeight;

  /// Chapter pill padding [top, right, bottom, left].
  static const double chapterPaddingTop = 6;
  static const double chapterPaddingRight = 14;
  static const double chapterPaddingBottom = 6;
  static const double chapterPaddingLeft = 12;
  static const double chapterGap = 6;
  static const double chapterIconWidthFactor = 18 / designWidth;
  static const double chapterIconHeightFactor = 18.75 / designHeight;

  /// Island sheet cell edge in source px (every island layer is 200×200).
  static const int islandFramePx = 200;

  /// Integer upscale of island sheets (pixel art stays sharp).
  static const int islandPixelScale = 2;

  /// Island stage edge on screen: [islandFramePx] × [islandPixelScale].
  static const double islandStageSize = islandFramePx * islandPixelScale * 1.0;

  /// Stage top in design y (402×874 frame, status bar included) = 296.
  static const double islandStageTopSafeFactor =
      (296 - statusBarDesignHeight) / safeCanvasDesignHeight;

  /// Side gap of the select-mode chevron row (design 13px).
  static const double islandChevronEdgeFactor = 13 / designWidth;

  /// Hero 64 canvas origin = foot − (34, 55) in source px.
  static const int islandHeroFootInCanvasX = 34;
  static const int islandHeroFootInCanvasY = 55;

  /// Hero foot point per island, in the 200×200 source frame (designer's
  /// proposal; may change). Keys are the new island ids.
  static const Map<String, Offset> islandHeroFeet = {
    'beach': Offset(66, 142),
    'green': Offset(68, 143),
    'volcano': Offset(84, 140),
    'snow': Offset(83, 136),
  };

  /// Island scale while selection mode is active.
  static const double islandSelectedScale = 0.94;

  /// Chevron size as a fraction of island group width.
  static const double islandChevronSizeFactor = 28 / designWidth;

  /// Opacity for disabled edge chevrons (first / last island).
  static const double islandChevronDisabledOpacity = 0.3;

  /// Gap between island select Done button and floating tab bar (design px).
  static const double islandSelectDoneBottomGap = 12;

  /// Horizontal padding inside the island select Done button.
  static const double islandSelectDonePaddingH = 28;

  /// Vertical padding inside the island select Done button.
  static const double islandSelectDonePaddingV = 12;

  /// Island + party bob amplitude in design px.
  static const double islandBobAmplitude = 5 / 3;

  /// Vertical band for drifting clouds (top of scene).
  static const double cloudLayerTopFactor = 0;
  static const double cloudLayerHeightFactor = 0.55;

  /// Far cloud opacity (behind decoration slot).
  static const double cloudFarOpacity = 0.75;

  /// Near cloud opacity (in front of decoration slot).
  static const double cloudNearOpacity = 0.95;

  /// Dragon sprite strip frame count / pixel size.
  static const int dragonFrameCount = 4;
  static const double dragonFrameWidth = 48;
  static const double dragonFrameHeight = 45;

  /// Display scale so the dragon stays a distant silhouette.
  static const double dragonScale = 0.85;

  /// Max body tilt along the flight tangent (radians).
  static const double dragonMaxTilt = 0.22;

  /// Quadratic flight path as fractions of the scene size.
  ///
  /// Start / end X sit off-screen by [dragonPathOffscreenWidths] dragon
  /// widths; peak X is the midpoint so horizontal speed stays constant.
  static const double dragonPathOffscreenWidths = 1.0;
  static const double dragonPathStartYFactor = 0.36;
  static const double dragonPathPeakXFactor = 0.5;
  static const double dragonPathPeakYFactor = 0.28;
  static const double dragonPathEndYFactor = 0.38;

  /// Cloud puff burst around appear / disappear.
  static const int dragonPuffCount = 5;
  static const double dragonPuffSpreadFactor = 0.045;
  static const double dragonPuffStartScale = 0.45;
  static const double dragonPuffEndScale = 1.15;
  static const double dragonPuffSizeFactor = 0.10;

  /// Party layout box (design 1535×1024 reference for individual char slots).
  ///
  /// Alpha bbox (250, 237)–(1299, 833); scale = min(122/1050, 134/597)
  /// so the visible trio matches cyan ~122×134, center x=193, feet y=584.
  static const double _partyFitScale = 122 / 1050;
  static const double _partyBoxLeft = 193 - ((250 + 1299) / 2) * _partyFitScale;
  static const double _partyBoxTop = 584 - 833 * _partyFitScale;
  static const double _partyBoxWidth = 1535 * _partyFitScale;
  static const double _partyBoxHeight = 1024 * _partyFitScale;

  static const double partyLeftFactor = _partyBoxLeft / designWidth;
  static const double partyTopFactor = _partyBoxTop / designHeight;
  static const double partyTopSafeFactor =
      (_partyBoxTop - statusBarDesignHeight) / safeCanvasDesignHeight;
  static const double partyWidthFactor = _partyBoxWidth / designWidth;
  static const double partyHeightFactor = _partyBoxHeight / designHeight;
  static const double partyHeightSafeFactor =
      _partyBoxHeight / safeCanvasDesignHeight;

  /// Design-px height of the party layout box (for bubble scale).
  static const double partyBoxDesignHeight = _partyBoxHeight;

  // Party character slots (0–1 within the party box / image space).
  // Measured from 「투명 배경 픽셀 아트 캐릭터 그룹.png」 alpha components.

  static const double partyFeetY = 833 / 1024;

  static const double partySeonghiCenterX = 464.5 / 1535;
  static const double partyBeobaekCenterX = 798.5 / 1535;
  static const double partyHwanoCenterX = 1105.5 / 1535;

  static const double partySeonghiHeadY = 271 / 1024;
  static const double partyBeobaekHeadY = 630 / 1024;
  static const double partyHwanoHeadY = 237 / 1024;

  static const double partySeonghiHeightFactor = 560 / 1024;
  static const double partyBeobaekHeightFactor = 204 / 1024;
  static const double partyHwanoHeightFactor = 597 / 1024;

  /// Source PNG aspect (width / height) for BoxFit.contain slots.
  static const double partySeonghiAspect = 430 / 560;
  static const double partyBeobaekAspect = 248 / 204;
  static const double partyHwanoAspect = 388 / 597;

  static const double partySeonghiWidthFactor =
      partySeonghiHeightFactor *
      partySeonghiAspect *
      (_partyBoxHeight / _partyBoxWidth);
  static const double partyBeobaekWidthFactor =
      partyBeobaekHeightFactor *
      partyBeobaekAspect *
      (_partyBoxHeight / _partyBoxWidth);
  static const double partyHwanoWidthFactor =
      partyHwanoHeightFactor *
      partyHwanoAspect *
      (_partyBoxHeight / _partyBoxWidth);

  /// Name-tag center X (same as character centers) and head-top Y.
  static const double partyNameTag1X = partySeonghiCenterX;
  static const double partyNameTag1Y = partySeonghiHeadY;
  static const double partyNameTag2X = partyBeobaekCenterX;
  static const double partyNameTag2Y = partyBeobaekHeadY;
  static const double partyNameTag3X = partyHwanoCenterX;
  static const double partyNameTag3Y = partyHwanoHeadY;

  /// Overlay sizes as fractions of the party box (keeps design px).
  static const double partyNameTag1WidthFactor = 66 / _partyBoxWidth;
  static const double partyNameTag1HeightFactor = 14 / _partyBoxHeight;
  static const double partyNameTag2WidthFactor = 64 / _partyBoxWidth;
  static const double partyNameTag2HeightFactor = 14 / _partyBoxHeight;
  static const double partyNameTag3WidthFactor = 72 / _partyBoxWidth;
  static const double partyNameTag3HeightFactor = 14 / _partyBoxHeight;

  /// Gap between name-tag bottom and character head top (design 2px).
  static const double partyNameTagHeadGapFactor = 2 / _partyBoxHeight;

  /// Gap between bubble tail tip and name-tag top (design 2px).
  static const double partyBubbleNameGapFactor = 2 / _partyBoxHeight;

  /// Max width for the combined human speech bubble.
  static const double partyCombinedBubbleMaxWidthFactor = 160 / _partyBoxWidth;

  /// Max width for the cat speech bubble.
  static const double partyCatBubbleMaxWidthFactor = 48 / _partyBoxWidth;

  /// Local X of the bubble tail tip (pixel-art recipe).
  static const double speechBubbleTailTipX = 10;

  /// Design height of the bubble tail below the box.
  static const double speechBubbleTailDesignHeight = 4;

  /// Design padding between box top and the first text line.
  static const double speechBubblePadTopDesign = 4;

  /// Design padding between the last text line and box bottom (tail excluded).
  static const double speechBubblePadBottomDesign = 8;

  /// Design horizontal padding inside the box.
  static const double speechBubblePadHDesign = 10;

  /// Party jump amplitude as a fraction of party box height (design 10px).
  static const double partyJumpHeightFactor = 10 / _partyBoxHeight;

  /// Vertical squash amount at bounce landings (0 disables).
  static const double partyBounceSquash = 0.08;

  /// Fraction of a bounce segment near landing used for squash.
  static const double partyBounceSquashWindow = 0.12;

  /// Name-tag padding [top, right, bottom, left].
  static const double nameTagPaddingTop = 1;
  static const double nameTagPaddingRight = 7;
  static const double nameTagPaddingBottom = 1;
  static const double nameTagPaddingLeft = 7;

  static const double plusLeftFactor = 314 / designWidth;
  static const double plusTopFactor = 687 / designHeight;
  static const double plusTopSafeFactor =
      (687 - statusBarDesignHeight) / safeCanvasDesignHeight;
  static const double plusWidthFactor = 60 / designWidth;
  static const double plusHeightFactor = 60 / designHeight;
  static const double plusHeightSafeFactor = 60 / safeCanvasDesignHeight;

  /// Home body maps to cyan y 54…805 (above the tab bar).
  static const double homeBodyDesignHeight = 805 - statusBarDesignHeight;

  /// Gap from tab-bar top (HomeScreen bottom) up to the plus bottom (805−747).
  static const double plusBottomFromTabFactor =
      (805 - 687 - 60) / homeBodyDesignHeight;

  /// Plus height as a fraction of the home body (above tab bar).
  static const double plusHeightInHomeFactor = 60 / homeBodyDesignHeight;

  static const double memoryLeftFactor = 23 / designWidth;
  static const double memoryTopFactor = 687 / designHeight;
  static const double memoryTopSafeFactor =
      (687 - statusBarDesignHeight) / safeCanvasDesignHeight;
  static const double memoryWidthFactor = 268 / designWidth;
  static const double memoryHeightFactor = 64 / designHeight;
  static const double memoryHeightSafeFactor = 64 / safeCanvasDesignHeight;

  /// Gap from tab-bar top up to the memory-card bottom (805 − 687 − 64).
  static const double memoryBottomFromTabFactor =
      (805 - 687 - 64) / homeBodyDesignHeight;

  /// Memory card height as a fraction of the home body (above tab bar).
  static const double memoryHeightInHomeFactor = 64 / homeBodyDesignHeight;

  /// Memory card inner layout (local design px → width/height factors).
  static const double memoryIconLeftFactor = 14 / 268;
  static const double memoryIconTopFactor = 17 / 64;
  static const double memoryIconWidthFactor = 28 / 268;
  static const double memoryIconHeightFactor = 29.17 / 64;
  static const double memoryTitleLeftFactor = 52 / 268;
  static const double memoryTitleTopFactor = 11 / 64;
  static const double memorySubTopFactor = 34 / 64;

  static const double tabBarLeftFactor = 29 / designWidth;
  static const double tabBarTopFactor = 805 / designHeight;
  static const double tabBarWidthFactor = 345 / designWidth;
  static const double tabBarHeightFactor = 48 / designHeight;

  /// Gap below the floating tab bar to the frame bottom (874 − 853 = 21).
  static const double tabBarBottomGapFactor = 21 / designHeight;

  /// Tab icon size (40 / 402).
  static const double tabBarIconSizeFactor = 40 / designWidth;

  /// Gap between tab icons (35 design px).
  static const double tabBarIconGapFactor = 35 / designWidth;

  /// Tab bar padding [top, right, bottom, left].
  /// Reduced by 1px vs cyan so a 1px [AppColors.tabBarStroke] border keeps
  /// the outer pill at 48× design height / 345 width.
  static const double tabBarPaddingTop = 3;
  static const double tabBarPaddingRight = 21;
  static const double tabBarPaddingBottom = 3;
  static const double tabBarPaddingLeft = 21;

  /// Light glass blur for the floating tab pill.
  static const double tabBarBlurSigma = 8;

  /// Bottom inset occupied by the floating tab bar (safe + gap + height).
  static double floatingTabBarOccupiedHeight({
    required double screenHeight,
    required double bottomSafeInset,
  }) {
    return bottomSafeInset +
        screenHeight * tabBarBottomGapFactor +
        screenHeight * tabBarHeightFactor;
  }

  static const double wordmarkLeftFactor = 19 / designWidth;
  static const double wordmarkTopFactor = 71 / designHeight;
  static const double wordmarkWidthFactor = 89 / designWidth;
  static const double wordmarkHeightFactor = 16 / designHeight;

  static const double headerStatIconWidthFactor = 21 / designWidth;
  static const double headerStatIconHeightFactor = 22 / designHeight;

  /// Gap between adventure-day and gold groups (7 / 402).
  static const double headerStatGroupGapFactor = 7 / designWidth;

  /// Gap between book icon and adventure-day label (7 / 402).
  static const double headerStatLabelGapFactor = 7 / designWidth;

  /// Gap between sparkle icon and gold number (~6.3 / 402).
  static const double headerStatGoldGapFactor = 6.3 / designWidth;

  /// Horizontal padding inside the gold cluster (~7 / 402).
  static const double headerStatGoldPaddingFactor = 7 / designWidth;

  /// Above this width, wrap the app in a centered phone frame.
  static const double mobileFrameBreakpoint = 600;

  /// Max content width inside [MobileFrame] on wide screens.
  static const double mobileFrameMaxWidth = 430;

  /// Gap below SafeArea before the header (12 / 874 → header at design y≈66).
  static const double headerTopInsetFactor = 12 / designHeight;

  /// Gap between header bottom and collapsed handle (16 / 874).
  static const double handleCollapsedTopGapFactor =
      (108 - 66 - 26) / designHeight;

  /// Design-px gap between expanded sheet bottom and tab-bar top (805 − 776).
  static const double expandedSheetBottomGap = 29;

  /// Gap between header bottom and collapsed task cards (33 / 874).
  ///
  /// Places the first card at cyan y=125 (SafeArea-relative ≈71):
  /// 66 (header top) + 26 (header) + 33 = 125.
  static const double collapsedTaskPanelTopGapFactor =
      (125 - 66 - 26) / designHeight;

  /// Collapsed task-band height: list viewport + dots/label.
  ///
  /// The collapsed black handle was removed (pull-to-expand replaces it);
  /// content is lifted so that gap is not left empty. Measured against
  /// screen height (tab bar already excluded by the shell).
  static double collapsedTaskAreaHeight(double screenHeight) {
    return collapsedTaskListHeight(screenHeight) + pageDotsBlockHeight;
  }

  /// Collapsed revolver list viewport ([collapsedTaskListHeightFactor]).
  static double collapsedTaskListHeight(double screenHeight) {
    return screenHeight * collapsedTaskListHeightFactor;
  }

  /// Island width as a fraction of available scene width.
  static const double islandWidthFactor = 0.88;

  /// Character width as a fraction of island width.
  static const double characterWidthFactor = 0.42;

  // --- Create form (Figma 334:366) ---

  /// Create-form left / right inset (29 / 402).
  static const double formSideFactor = 29 / designWidth;

  /// Gap below SafeArea before the title bar (62 − 54).
  static const double formTitleBarTopGap = 8;

  /// Title bar row height (close button diameter).
  static const double formTitleBarHeight = 36;

  /// Gap between title bar and first section (118 − 98).
  static const double formTitleBarBottomGap = 20;

  /// Round icon button diameter (close, checklist add).
  static const double formRoundButtonSize = 36;

  /// Icon size inside round buttons and value rows.
  static const double formIconSize = 20;

  /// Small remove icon inside checklist rows / time row.
  static const double formSmallIconSize = 16;

  /// Gap between sections.
  static const double formSectionGap = 12;

  /// Gap between a section label and its card.
  static const double formLabelGap = 8;

  /// Inner padding of a section card.
  static const double formCardPadding = 14;

  /// Gap between rows inside a section card.
  static const double formRowGap = 10;

  /// Input / value row height.
  static const double formFieldHeight = 48;

  /// Tag dropdown height.
  static const double formDropdownHeight = 56;

  /// Input / value row corner radius.
  static const double radiusInput = 14;

  /// Input left padding.
  static const double formFieldPaddingLeft = 16;

  /// Input right padding (icon side).
  static const double formFieldPaddingRight = 12;

  /// Gap between float label and value in the tag dropdown.
  static const double formFloatLabelGap = 2;

  /// Checklist item row height.
  static const double formChecklistItemHeight = 36;

  /// Repeat switch row height.
  static const double formSwitchRowHeight = 30;

  /// Gap between a form row and the small hint text under it (repeat rule).
  static const double formHintGap = 6;

  /// Weekly repeat weekday chip height.
  static const double formWeekdayChipHeight = 36;

  /// Gap between weekday chips (and above the chip row).
  static const double formWeekdayChipGap = 4;

  /// Primary button height.
  static const double formButtonHeight = 56;

  /// Gap below the primary button above the device safe area (874 − 840).
  static const double formButtonBottomGap = 34;

  /// Gap above the fixed bottom button area.
  static const double formButtonTopGap = 16;

  // --- Goal bundle form (Figma 334:460) ---

  /// Gap between a small in-card label and its field.
  static const double formSubLabelGap = 6;

  /// Flex of the target field vs [formUnitFlex] in the target / unit row.
  static const int formTargetFlex = 2;

  /// Flex of the unit field in the target / unit row.
  static const int formUnitFlex = 1;

  /// "+ Add item" outline button height.
  static const double formAddItemHeight = 52;

  /// "+ Add item" outline button stroke width.
  static const double formAddItemBorderWidth = 1.5;

  // --- Plus menu sheet (Figma 357:355) ---

  /// Plus-menu sheet top corner radius.
  static const double radiusSheetTop = 20;

  /// Plus-menu sheet horizontal padding.
  static const double createMenuPaddingH = 24;

  /// Plus-menu sheet top padding (above handle).
  static const double createMenuPaddingTop = 12;

  /// Plus-menu sheet bottom padding (above device safe area).
  static const double createMenuPaddingBottom = 28;

  /// Gap between handle and rows / between rows.
  static const double createMenuGap = 8;

  /// Plus-menu handle bar width.
  static const double createMenuHandleWidth = 40;

  /// Plus-menu row height.
  static const double createMenuRowHeight = 56;

  /// Plus-menu row inner horizontal padding.
  static const double createMenuRowPaddingH = 4;

  /// Plus-menu row icon size.
  static const double createMenuIconSize = 24;

  /// Gap between row icon and label.
  static const double createMenuIconGap = 14;

  // --- Calendar card (Figma 349:895) ---

  /// Calendar card left / right inset on screen (29 / 402).
  static const double calendarSideFactor = 29 / designWidth;

  /// Inner padding of the calendar card.
  static const double calendarCardPadding = 14;

  /// Header row height (round nav buttons, pill).
  static const double calendarHeaderHeight = 32;

  /// Round previous / next month button diameter.
  static const double calendarNavButtonSize = 32;

  /// Chevron size inside the round nav buttons.
  static const double calendarNavIconSize = 20;

  /// Gap between a nav button and the month title (42 − 32).
  static const double calendarHeaderGap = 10;

  /// Header trailing slot max width as a fraction of the header width.
  static const double calendarTrailingMaxWidthFactor = 0.4;

  /// Opacity of a nav button that cannot move further.
  static const double calendarNavDisabledOpacity = 0.4;

  /// Gap between header and hint, and between hint and weekdays.
  static const double calendarHintGap = 8;

  /// Weekday label row height.
  static const double calendarWeekdayHeight = 22;

  /// Gap between weekday row and the date grid.
  static const double calendarWeekdayGap = 4;

  /// One week row height in the date grid.
  static const double calendarDayRowHeight = 38;

  /// Selected / today circle diameter.
  static const double calendarDayCircleSize = 34;

  /// Header pill (save, select) height.
  static const double calendarPillHeight = 32;

  /// Header pill horizontal padding.
  static const double calendarPillPaddingH = 14;

  /// Date picker overlay scale at the start of its entrance.
  static const double appDatePickerStartScale = 0.95;

  // --- Stats tab ---

  /// Gap below SafeArea before the stats calendar card.
  static const double statsTopGap = 12;

  /// Gap between the calendar, the results title and result cards.
  static const double statsSectionGap = 12;

  /// Gap between rows inside a goal result card.
  static const double statsCardRowGap = 8;

  /// "Achieved!" pill height.
  static const double statsAchievedPillHeight = 24;

  /// Start / stop stopwatch button height (matches round buttons).
  static const double statsTimerButtonHeight = 36;

  /// Start / stop stopwatch button horizontal padding.
  static const double statsTimerButtonPaddingH = 12;

  /// Gap between − / + / stopwatch controls.
  static const double statsControlGap = 8;

  /// Bundle picker sheet row height (name + count / tag line).
  static const double statsBundleRowHeight = 60;

  /// Gap between the weekly and monthly performance buttons.
  static const double statsPerformanceButtonGap = 8;

  /// Border width that marks the selected performance button.
  static const double statsPerformanceSelectedBorderWidth = 2;

  // --- Shop (character tab, Figma 402×874) ---

  /// Shop content Y → factor within MainShell body (status bar → tab bar).
  static double shopBodyTopFactor(double cyanY) =>
      (cyanY - statusBarDesignHeight) / homeBodyDesignHeight;

  /// Shop content height → factor within MainShell body.
  static double shopBodyHeightFactor(double cyanH) =>
      cyanH / homeBodyDesignHeight;

  /// Shop side inset (29 / 402). Same as [formSideFactor].
  static const double shopSideFactor = 29 / designWidth;

  /// Top row height (title pill + currency pill).
  static const double shopTopRowHeight = 40;

  /// Title pill width / design width (72 / 402).
  static const double shopTitlePillWidthFactor = 72 / designWidth;

  /// Title pill horizontal padding.
  static const double shopTitlePillPaddingH = 22;

  /// Currency pill left padding.
  static const double shopCurrencyPillPaddingLeft = 14;

  /// Currency pill right padding.
  static const double shopCurrencyPillPaddingRight = 16;

  /// Gap between coin icon, value, and unit in the currency pill.
  static const double shopCurrencyPillGap = 6;

  /// Light-power sparkle icon size inside the currency pill (20×20).
  static const double shopCoinSize = 20;

  /// Currency / title pill border width.
  static const double shopCurrencyPillBorderWidth = 1;

  /// Character preview slot left (127 / 402).
  static const double shopCharacterLeftFactor = 127 / designWidth;

  /// Character preview slot width (149 / 402).
  static const double shopCharacterWidthFactor = 149 / designWidth;

  /// Character preview slot height (216 design px).
  static const double shopCharacterHeight = 216;

  /// One hero frame's canvas edge. Sheets are this wide per frame.
  static const int heroFrameSize = 64;

  /// Blink frames in the idle body sheet (sheet width is 10 × [heroFrameSize]).
  static const int heroIdleFrameCount = 10;

  /// Integer shop preview scale (64 → 128). Never fractional.
  static const int heroPreviewScale = 2;

  /// Shadow sprite top edge on the 64 canvas (the image itself is 64×7).
  static const int heroShadowSourceTop = 52;

  /// Frames in each hero attack composite sheet.
  static const int heroAttackFrameCount = 6;

  /// Played frames of each attack VFX sheet; the empty fifth cell is skipped.
  static const int vfxFrameCount = 4;

  /// Cells in an attack VFX sheet, including the empty last cell.
  static const int vfxSheetCellCount = 5;

  /// Edge of one attack VFX frame in source pixels.
  static const int vfxFrameSize = 32;

  /// Sword impact frame, 1-based (F3), when the slash VFX starts.
  static const int swordImpactFrame = 3;

  /// Staff impact frame, 1-based (F3), when the slam VFX starts.
  static const int staffImpactFrame = 3;

  /// Bow frame, 1-based (F4), when the arrow is released.
  static const int bowImpactFrame = 4;

  /// Sword slash VFX center on the hero's 64 canvas.
  static const Offset swordVfxCenter = Offset(60, 36);

  /// Staff slam VFX center on the hero's 64 canvas.
  static const Offset staffVfxCenter = Offset(46, 56);

  /// Arrow center at launch, on the hero's 64 canvas.
  static const Offset bowArrowLaunchAnchor = Offset(39, 37);

  /// Source pixels the arrow travels to the right before the bow hit VFX.
  static const int bowArrowFlightDistance = 48;

  /// Arrow sprite width in source pixels.
  static const int bowArrowWidth = 27;

  /// Arrow sprite height in source pixels.
  static const int bowArrowHeight = 7;

  /// Halves a sprite so its center can sit on an anchor point.
  static const double spriteCenterDivisor = 2;

  /// Beach monster foot points on the 200×200 island, waves 0, 1, 2.
  static const List<Offset> beachMonsterFeet = [
    Offset(142, 141),
    Offset(140, 141),
    Offset(150, 141),
  ];

  /// Foot row inside each monster frame, waves 0, 1, 2.
  static const List<int> beachMonsterFootRows = [14, 24, 73];

  /// Horizontal center of each monster frame, waves 0, 1, 2.
  static const List<int> beachMonsterCenters = [8, 14, 44];

  /// Monster frame width in source pixels, waves 0, 1, 2.
  static const List<int> beachMonsterFrameWidths = [16, 32, 88];

  /// Monster frame height in source pixels, waves 0, 1, 2.
  static const List<int> beachMonsterFrameHeights = [16, 32, 88];

  /// Idle frame count of each monster sheet, waves 0, 1, 2.
  static const List<int> beachMonsterFrameCounts = [2, 8, 5];

  /// Top row of visible pixels in each monster frame, waves 0, 1, 2.
  static const List<int> beachMonsterTopRows = [1, 6, 9];

  /// Shadow width in source pixels, waves 0, 1, 2.
  static const List<int> beachMonsterShadowWidths = [16, 32, 88];

  /// Shadow height in source pixels, waves 0, 1, 2.
  static const List<int> beachMonsterShadowHeights = [3, 5, 14];

  /// Source pixels the monster is pushed right on a hit.
  static const int monsterKnockbackDistance = 2;

  /// Source pixels the island stage moves during a hit shake.
  static const int battleStageShakeDistance = 2;

  /// Width of one HP cell in source pixels.
  static const int monsterHpCellWidth = 3;

  /// Height of the HP bar in source pixels.
  static const int monsterHpBarHeight = 3;

  /// Gap between HP cells in source pixels.
  static const int monsterHpCellGap = 1;

  /// Border around the HP bar in source pixels.
  static const int monsterHpBarBorder = 1;

  /// Gap between the monster's head and the HP bar, source pixels.
  static const int monsterHpBarGap = 3;

  /// Gap between the monster name and the HP bar, source pixels.
  static const int monsterNameGap = 1;

  /// Width reserved for the name and HP bar, source pixels.
  static const int monsterLabelWidth = 96;

  /// Height of the name line in source pixels.
  static const int monsterNameHeight = 10;

  /// Number of light pieces scattered when a monster is purified.
  static const int purifyParticleCount = 14;

  /// Smallest light piece edge in source pixels.
  static const int purifyParticleMinSize = 2;

  /// Largest light piece edge in source pixels.
  static const int purifyParticleMaxSize = 4;

  /// How far light pieces rise, source pixels.
  static const int purifyParticleRise = 28;

  /// How far light pieces spread sideways, source pixels.
  static const int purifyParticleSpread = 22;

  /// Boss notice width as a fraction of the island stage.
  static const double bossNoticeWidthFactor = 0.86;

  /// Boss notice height in logical pixels.
  static const double bossNoticeHeight = 44;

  /// Boss notice distance from the top of the island stage, logical pixels.
  static const double bossNoticeTop = 8;

  /// Category tabs width (345 / 402). Same as [cardWidthFactor].
  static const double shopCategoryWidthFactor = 345 / designWidth;

  /// Category tabs row height (label + underline + divider).
  static const double shopCategoryHeight = 37;

  /// Top padding above each category tab label.
  static const double shopCategoryTabPaddingTop = 8;

  /// Gap between category label and underline.
  static const double shopCategoryUnderlineGap = 6;

  /// Selected category underline width.
  static const double shopCategoryUnderlineWidth = 30;

  /// Selected category underline height.
  static const double shopCategoryUnderlineHeight = 3;

  /// Selected category underline corner radius.
  static const double shopCategoryUnderlineRadius = 2;

  /// Category tabs bottom divider thickness.
  static const double shopCategoryDividerHeight = 1;

  /// Item grid area width (345 / 402).
  static const double shopItemsWidthFactor = 345 / designWidth;

  /// Design Y of the shop top row (includes status bar).
  static const double shopTopRowDesignY = 86;

  /// Design Y of the character preview slot (includes status bar).
  static const double shopCharacterDesignY = 215;

  /// Design Y of the category tabs (includes status bar).
  static const double shopCategoryDesignY = 454;

  /// Design Y of the item grid area (includes status bar).
  static const double shopItemsDesignY = 520;

  /// Shop item grid cross-axis / main-axis gap (3-column cards).
  static const double shopItemGridGap = 12;

  /// Bottom padding under the item grid so floating tab bar does not cover cards.
  static const double shopItemAreaBottomPadding = 100;

  /// Temporary shop item card corner radius.
  static const double shopItemCardRadius = 12;

  /// Sparkle icon size on shop item cards.
  static const double shopItemCardIconSize = 16;

  /// Gap between sparkle and price / status on shop item cards.
  static const double shopItemCardPriceGap = 4;

  /// Shop item card border width when equipped.
  static const double shopItemCardBorderWidth = 1.5;

  // --- Detail popup (Figma Frame 10, design width 360) ---

  /// Popup width / design width (360 / 402).
  static const double detailPopupWidthFactor = 360 / designWidth;

  /// Vertical screen margin outside the popup (max-height = screen − 2× this).
  static const double detailPopupScreenMarginV = 40;

  /// Popup corner radius.
  static const double detailPopupRadius = 28;

  /// Popup horizontal padding.
  static const double detailPopupPaddingH = 34;

  /// Popup top padding.
  static const double detailPopupPaddingTop = 30;

  /// Popup bottom padding.
  static const double detailPopupPaddingBottom = 30;

  /// Header circular back / close button diameter.
  static const double detailPopupHeaderButtonSize = 33;

  /// Header button border width.
  static const double detailPopupHeaderButtonBorderWidth = 1;

  /// Gap between back button and title.
  static const double detailPopupHeaderTitleGap = 10;

  /// Gap below the header before the art area.
  static const double detailPopupArtTopGap = 30;

  /// Art area height (design 281).
  static const double detailPopupArtHeight = 281;

  /// Art area corner radius.
  static const double detailPopupArtRadius = 26;

  /// Art area border width.
  static const double detailPopupArtBorderWidth = 1;

  /// Placeholder icon size when art is missing.
  static const double detailPopupArtPlaceholderIconSize = 48;

  /// Badge (number / status) height.
  static const double detailPopupBadgeHeight = 20;

  /// Badge corner radius.
  static const double detailPopupBadgeRadius = 10;

  /// Badge horizontal padding.
  static const double detailPopupBadgePaddingH = 8;

  /// Badge inset from art corners.
  static const double detailPopupBadgeInset = 9;

  /// Badge border width.
  static const double detailPopupBadgeBorderWidth = 1;

  /// Gap below art before the name.
  static const double detailPopupNameTopGap = 12;

  /// Gap below name before chips.
  static const double detailPopupChipTopGap = 6;

  /// Chip height.
  static const double detailPopupChipHeight = 25;

  /// Chip corner radius.
  static const double detailPopupChipRadius = 12;

  /// Chip horizontal padding.
  static const double detailPopupChipPaddingH = 12;

  /// Gap between chips.
  static const double detailPopupChipGap = 7;

  /// Gap below chips (or name) before description / info panel.
  static const double detailPopupBodyTopGap = 12;

  /// Info panel top gap (after description or name/chips).
  static const double detailPopupInfoTopGap = 12;

  /// Info panel corner radius.
  static const double detailPopupInfoRadius = 20;

  /// Info panel horizontal padding.
  static const double detailPopupInfoPaddingH = 16;

  /// Info panel vertical padding.
  static const double detailPopupInfoPaddingV = 13;

  /// Gap between info rows.
  static const double detailPopupInfoRowGap = 8;

  /// Info panel border width.
  static const double detailPopupInfoBorderWidth = 1;

  /// Gap above the primary action button.
  static const double detailPopupActionTopGap = 23;

  /// Action button width / content width (228 / 292).
  static const double detailPopupActionWidthFactor = 228 / 292;

  /// Action button height.
  static const double detailPopupActionHeight = 42;

  /// Action button corner radius.
  static const double detailPopupActionRadius = 21;

  /// Sparkle icon size in the buy action leading.
  static const double detailPopupActionIconSize = 20;

  /// Gap between sparkle and price in the buy action.
  static const double detailPopupActionIconGap = 6;

  /// Gap above the action button for the message line.
  static const double detailPopupMessageBottomGap = 8;

  /// Info-row value leading icon size (price sparkle).
  static const double detailPopupInfoIconSize = 16;

  /// Gap between info-row leading icon and value text.
  static const double detailPopupInfoIconGap = 4;

  /// Swipe distance / card width that arms deletion in the expanded task sheet.
  /// Larger values require a longer pull.
  static const double swipeDeleteThresholdRatio = 0.45;

  /// Maximum left swipe distance as a fraction of the card width.
  static const double swipeDeleteMaxRatio = 0.7;

  /// Peak scale of the delete X during its one-shot pop.
  static const double swipeDeletePopScale = 1.35;

  /// Delete X icon size in the expanded task sheet swipe action.
  static const double swipeDeleteIconSize = 28.0;

  /// Material fallback icon size relative to a bottom-tab icon slot.
  static const double tabBarFallbackIconFactor = 0.72;

  /// My Home floor back corner height / screen height.
  static const double myHomeFloorBackFactor = 0.36;

  /// My Home floor side corners height / screen height.
  static const double myHomeFloorSideFactor = 0.62;

  /// My Home floor front corner height / screen height.
  static const double myHomeFloorFrontFactor = 1.0;

  /// My Home outline stroke for room polygons.
  static const double myHomeOutlineWidth = 2;

  /// My Home character and furniture box width / screen width.
  static const double myHomeActorWidthFactor = 0.22;

  /// My Home character and furniture box height / screen height.
  static const double myHomeActorHeightFactor = 0.16;

  /// My Home furniture shape height / actor box height.
  static const double myHomeFurnitureShapeFactor = 0.68;

  /// My Home drawer height / screen height.
  static const double myHomeDrawerHeightFactor = 0.45;

  /// My Home top overlay button height.
  static const double myHomeTopButtonHeight = 36;

  /// My Home overlay icon size.
  static const double myHomeOverlayIconSize = 20;

  /// My Home drawer handle width / screen width.
  static const double myHomeDrawerHandleWidthFactor = 0.14;

  /// My Home drawer corner radius.
  static const double myHomeDrawerRadius = 24;

  /// My Home card corner radius.
  static const double myHomeCardRadius = 14;

  /// My Home selected card border width.
  static const double myHomeSelectedBorderWidth = 3;

  /// My Home furniture drag border width.
  static const double myHomeDragBorderWidth = 3;

  /// Stroke width of diagonal wood plank lines on the My Home floor.
  static const double myHomePlankLineWidth = 1.5;

  /// Distance between floor plank lines, in isometric grid cells.
  static const double myHomePlankSpacingCells = 0.5;

  /// Integer pixel scale of the My Home wardrobe image at the design size.
  static const int myHomeWardrobePixelScale = 2;

  /// Integer pixel scale of the My Home corner lamp at the design size.
  static const int myHomeLampPixelScale = 2;

  /// Source width of one My Home wardrobe frame, in pixels.
  static const double myHomeWardrobeSourceWidth = 96;

  /// Source height of one My Home wardrobe frame, in pixels.
  static const double myHomeWardrobeSourceHeight = 96;

  /// Source width of the My Home corner lamp, in pixels.
  static const double myHomeLampSourceWidth = 64;

  /// Source height of the My Home corner lamp, in pixels.
  static const double myHomeLampSourceHeight = 96;

  /// Number of horizontal frames in the My Home wardrobe animation sheet.
  static const int myHomeWardrobeSheetFrames = 9;

  /// Last frame index played by the My Home wardrobe door animation (f0 to f8).
  static const int myHomeWardrobeLastFrame = 8;

  /// Horizontal center of the wardrobe on the floor / world width.
  static const double myHomeWardrobeFloorXFactor = 0.84;

  /// Distance below the right wall where the wardrobe stands / world height.
  static const double myHomeWardrobeFloorDropFactor = 0.035;

  /// Horizontal center of the corner lamp on the floor / world width.
  static const double myHomeLampFloorXFactor = 0.58;

  /// Distance below the left wall where the corner lamp stands / world height.
  static const double myHomeLampFloorDropFactor = 0.03;

  /// Stroke width of the faint My Home placement grid lines.
  static const double myHomeGridLineWidth = 1;

  /// Stroke width of the highlighted My Home placement cell.
  static const double myHomeGridHighlightWidth = 2;

  /// Upward lift of My Home furniture while it is moved by long press.
  static const double myHomeFurnitureLift = 10;

  /// Scale of My Home furniture while it is moved by long press.
  static const double myHomeFurnitureLiftScale = 1.04;

  /// My Home wardrobe hit area width / screen width.
  static const double myHomeWardrobeWidthFactor = 0.2;

  /// My Home wardrobe hit area height / screen height.
  static const double myHomeWardrobeHeightFactor = 0.22;

  /// Character feet in the My Home floor: normalized u.
  static const double myHomeCharacterU = 0.5;

  /// Character feet in the My Home floor: normalized v.
  static const double myHomeCharacterV = 0.5;

  /// Lowest normalized coordinate chosen by My Home auto movement.
  static const double myHomeAutoCoordMin = 0.14;

  /// Highest normalized coordinate chosen by My Home auto movement.
  static const double myHomeAutoCoordMax = 0.86;

  /// Depth offset that places the character in front of furniture.
  static const double myHomeFurnitureFrontOffset = 0.06;

  /// Normalized diagonal distance that uses the longest walk duration.
  static const double myHomeMoveDistanceSpan = 1.1;

  /// Upward hop height of the My Home character step bounce.
  static const double myHomeStepBounceHeight = 5;

  /// Distance from the top of the character box to the interaction bubble top.
  static const double myHomeBubbleLift = 28;

  /// Height of the My Home auto mode badge.
  static const double myHomeAutoBadgeHeight = 22;

  /// My Home room world size / viewport size on each axis.
  static const double myHomeWorldScale = 1.35;

  /// Low front wall height / My Home world height.
  static const double myHomeFrontWallHeightFactor = 0.08;

  /// Normalized floor coordinate at or below which the camera target is 0.
  static const double myHomeCameraCoordStart = 0.22;

  /// Normalized floor coordinate at or above which the camera target is max.
  static const double myHomeCameraCoordEnd = 0.78;

  /// Default My Home camera zoom.
  static const double myHomeDefaultZoom = 1;

  /// Largest My Home camera zoom.
  static const double myHomeMaxZoom = 1.5;

  /// Diorama zoom / zoom that exactly fits the room, leaving a margin.
  static const double myHomeDioramaFitFactor = 0.86;

  /// Zoom multiplier for one press of a My Home zoom button.
  static const double myHomeZoomButtonStep = 1.25;

  /// Distance from the default zoom within which the zoom buttons snap to it.
  static const double myHomeZoomSnapRange = 0.05;

  /// Exponential My Home zoom rate per scrolled mouse wheel pixel.
  static const double myHomeZoomWheelRate = 0.0015;

  /// Wall thickness around the zoomed-out My Home diorama.
  static const double myHomeDioramaWallThickness = 10;

  /// Height of the base slab below the My Home diorama.
  static const double myHomeDioramaBaseHeight = 16;

  /// Pixel outline width of the My Home diorama.
  static const double myHomeDioramaOutlineWidth = 3;

  /// Downward distance of the My Home diorama drop shadow.
  static const double myHomeDioramaShadowDrop = 16;

  /// Blur sigma of the My Home diorama drop shadow.
  static const double myHomeDioramaShadowBlur = 12;

  /// Height the My Home character rises while carried.
  static const double myHomeCarryLift = 26;

  /// Largest carry sway angle in radians.
  static const double myHomeCarryMaxAngle = 0.95;

  /// Spring strength that pulls the carried character back upright.
  static const double myHomeCarryStiffness = 38;

  /// Damping applied to the carried character's angular velocity.
  static const double myHomeCarryDamping = 2.0;

  /// Angular impulse caused by horizontal carry movement.
  static const double myHomeCarryInertia = 0.15;

  /// Small idle sway amplitude added while the character is held still.
  static const double myHomeCarryIdleSway = 0.85;

  /// Angular frequency of the idle carry sway.
  static const double myHomeCarryIdleFrequency = 4.2;

  /// Scale of the grounded pixel shadow while the character is fully lifted.
  static const double myHomeLiftedShadowScale = 0.82;

  /// Opacity of the grounded pixel shadow while the character is fully lifted.
  static const double myHomeLiftedShadowOpacity = 0.72;

  /// Width of the shadow under a carried character / actor width.
  static const double myHomeCarryShadowWidthFactor = 0.55;

  /// Height of the shadow under a carried character.
  static const double myHomeCarryShadowHeight = 10;

  /// Opacity of the shadow under a carried character.
  static const double myHomeCarryShadowOpacity = 0.22;

  /// Wardrobe overlay height / screen height.
  static const double myHomeWardrobeOverlayHeightFactor = 0.72;

  /// Corner radius of the wardrobe overlay panel.
  static const double myHomeWardrobePanelRadius = 20;

  /// Top corner radius of the wardrobe overlay folder tabs.
  static const double myHomeWardrobeTabRadius = 12;

  /// Height of the wardrobe overlay folder tabs.
  static const double myHomeWardrobeTabHeight = 40;

  /// Diameter of the wardrobe overlay close button.
  static const double myHomeWardrobeCloseSize = 32;

  /// Number of columns in the wardrobe overlay item grid.
  static const int myHomeWardrobeGridColumns = 4;

  /// Width / height of a wardrobe overlay item card.
  static const double myHomeWardrobeCardAspect = 0.82;

  /// Corner radius of a wardrobe overlay item card.
  static const double myHomeWardrobeCardRadius = 12;

  /// Border width of an equipped wardrobe overlay item card.
  static const double myHomeWardrobeCardBorderWidth = 2;

  /// Size of the star icon inside a wardrobe overlay price pill.
  static const double myHomeWardrobePriceIconSize = 12;

  /// Weapon shop overlay height / screen height.
  static const double myHomeWeaponShopOverlayHeightFactor = 0.78;

  /// Height of the striped awning at the top of the weapon shop.
  static const double myHomeWeaponShopAwningHeight = 64;

  /// Number of vertical stripes across the weapon shop awning.
  static const int myHomeWeaponShopAwningStripes = 10;

  /// Depth of the wavy scallops along the bottom of the weapon shop awning.
  static const double myHomeWeaponShopAwningScallop = 10;

  /// Height of the yellow underline under the selected weapon shop tab.
  static const double myHomeWeaponShopUnderlineHeight = 3;

  /// Number of columns in the weapon shop grids.
  static const int myHomeWeaponShopGridColumns = 3;

  /// Width / height of a weapon shop card.
  static const double myHomeWeaponShopCardAspect = 0.72;

  /// Size of the fallback weapon icon on a weapon shop card.
  static const double myHomeWeaponShopIconSize = 36;

  /// Discount percentage of the sale weapon in today's deals.
  static const int myHomeWeaponShopSalePercent = 30;

  /// Opacity of the icon on a locked weapon card.
  static const double myHomeWeaponShopLockedOpacity = 0.35;

  /// Width of the mini XP progress bar beside the weapon shop level badge,
  /// as a fraction of the screen width.
  static const double myHomeWeaponShopXpBarWidthFactor = 0.16;

  /// Height of the mini XP progress bar beside the weapon shop level badge.
  static const double myHomeWeaponShopXpBarHeight = 6;

  /// Diameter of the circular spotlight behind the weapon on the level-up view.
  static const double myHomeWeaponLevelUpSpotlightSize = 112;

  /// Size of the enlarged weapon icon on the level-up view.
  static const double myHomeWeaponLevelUpIconSize = 72;

  /// Height of the attack progress bar on the weapon level-up view.
  static const double myHomeWeaponLevelUpBarHeight = 8;

  /// Height of the main level-up button.
  static const double myHomeWeaponLevelUpButtonHeight = 48;

  /// Settings list side inset as a fraction of screen width (29 / 402).
  static const double settingsSideFactor = 29 / designWidth;

  /// Settings row minimum height.
  static const double settingsRowHeight = 52;

  /// Settings row horizontal padding.
  static const double settingsRowPaddingH = 16;

  /// Settings trailing chevron and back icon size.
  static const double settingsIconSize = 20;

  /// Divider thickness between rows in a settings card.
  static const double settingsDividerHeight = 1;

  /// Bottom padding under the settings list so the floating tab bar area stays clear.
  static const double settingsBottomPadding = 100;

  /// Maximum characters allowed in the island name input.
  static const int settingsIslandNameMaxLength = 20;
}
