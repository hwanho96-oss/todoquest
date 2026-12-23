import 'package:flutter/material.dart';

/// Shared color constants that are not background-palette specific.
abstract final class AppColors {
  static const Color transparent = Colors.transparent;
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Home sky fallback / frame background (#50C9F4). Matches [skyFallback].
  /// Previously #2F86A6; aligned to Figma home visual spec.
  static const Color skyTeal = skyFallback;

  /// Frame / status-bar sky behind the background image (#50C9F4).
  static const Color skyFallback = Color(0xFF50C9F4);

  /// White at ~12% opacity for translucent input fields on dark backgrounds.
  static const Color white12 = Color(0x1FFFFFFF);

  /// Soft white border for translucent fields.
  static const Color white24 = Color(0x3DFFFFFF);

  /// Slightly dimmed white for secondary / hint text.
  static const Color white70 = Color(0xB3FFFFFF);

  /// White at 74% — completed card time/memo.
  static const Color white74 = Color(0xBDFFFFFF);

  /// White at 85% — chapter pill subtitle.
  static const Color white85 = Color(0xD9FFFFFF);

  /// White at 25% — inactive page dots fill.
  static const Color white25 = Color(0x40FFFFFF);

  /// White at 90% — inactive page dots stroke.
  static const Color white90 = Color(0xE6FFFFFF);

  /// Dark text for light backgrounds (#1A1A1A). Prefer [inkPixel] for home cyan UI.
  static const Color ink = Color(0xFF1A1A1A);

  /// Figma home ink (#141210) — check outline, speech bubble, memory title.
  static const Color inkPixel = Color(0xFF141210);

  /// Secondary dark text for light backgrounds.
  static const Color inkSecondary = Color(0xFF5C5C5C);

  /// Name-tag text (#1F2A2E).
  static const Color textDark = Color(0xFF1F2A2E);

  /// Header stats / gold pill text (#4E4A71).
  static const Color textPurple = Color(0xFF4E4A71);

  /// Incomplete reward pill text (#6E6A75).
  static const Color textOnLight = Color(0xFF6E6A75);

  /// Completed reward pill text (#6A4A00).
  static const Color textOnGold = Color(0xFF6A4A00);

  /// Memory card secondary text (#6E6A64).
  static const Color textMuted = Color(0xFF6E6A64);

  /// Incomplete card time/memo (#F7F7F7).
  static const Color subtitle = Color(0xFFF7F7F7);

  /// Task card glass teal base (#25363C). Use [cardTeal20] / [cardTeal70] for fills.
  static const Color cardTeal = Color(0xFF25363C);

  /// Incomplete task card glass fill (#25363C at 20%).
  static const Color cardTeal20 = Color(0x3325363C);

  /// Completed task card glass fill (#25363C at 70%).
  static const Color cardTeal70 = Color(0xB325363C);

  /// Progress bar / completed check fill (#F2C14E).
  static const Color gold = Color(0xFFF2C14E);

  /// Check highlight / chapter label (#FFE08A).
  static const Color goldHi = Color(0xFFFFE08A);

  /// Completed reward pill background (#FFE7A0).
  static const Color rewardGold = Color(0xFFFFE7A0);

  /// Unchecked quest check fill (#656565 at 54%).
  static const Color checkUncheckedFill = Color(0x8A656565);

  /// Unchecked quest check top highlight (#DCDCDC).
  static const Color checkUncheckedHi = Color(0xFFDCDCDC);

  /// Fullscreen sheet fill (white 10.2%).
  static const Color sheetFill = Color(0x1AFFFFFF);

  /// Sheet 1px stroke (white 34.9%).
  static const Color sheetStroke = Color(0x59FFFFFF);

  /// Progress track (white 30.2%).
  static const Color track = Color(0x4DFFFFFF);

  /// Section label (white 74.1%).
  static const Color section = Color(0xBDFFFFFF);

  /// Section divider line (white 25.1%).
  static const Color sectionLine = Color(0x40FFFFFF);

  /// Gold progress pill fill (white 54%).
  static const Color pillWhite = Color(0x8AFFFFFF);

  /// Floating tab bar glass (white 20%).
  static const Color tabBar = Color(0x33FFFFFF);

  /// Floating tab bar 1px light edge (white ≈65%).
  static const Color tabBarStroke = Color(0xA6FFFFFF);

  /// Name-tag background (white 82%).
  static const Color nameTag = Color(0xD1FFFFFF);

  /// Chapter pill background (#1F2A2E at 92%).
  static const Color toastBg = Color(0xEB1F2A2E);

  /// Memory card inner fill (#FFF9EC).
  static const Color memoryFill = Color(0xFFFFF9EC);

  /// Island selection scrim (black ≈54%) — sky / chrome stay faintly visible.
  static const Color islandSelectDim = Color(0x8A000000);

  /// Panel handle bar (black 50%).
  static const Color handle = Color(0x80000000);

  /// Light field fill for bright backgrounds (~12% black).
  static const Color black12 = Color(0x1F000000);

  /// Soft dark border for light fields.
  static const Color black24 = Color(0x3D000000);

  /// Create-form inset fill: input, switch track, round button (#25363C at 35%).
  static const Color fieldInset = Color(0x5925363C);

  /// White at 40% — disabled primary button text.
  static const Color white40 = Color(0x66FFFFFF);

  /// White at 50% — plus-menu sheet handle bar.
  static const Color white50 = Color(0x80FFFFFF);

  /// White at 55% — shop category tab unselected label.
  static const Color white55 = Color(0x8CFFFFFF);

  /// White at 18% — shop category tab bottom divider.
  static const Color white18 = Color(0x2EFFFFFF);

  /// Shop screen solid background (#50C9F4). Same value as [skyFallback].
  static const Color shopBackground = skyFallback;

  /// Detail popup panel fill (#2A5B6B) — Frame 10 / shop item detail.
  static const Color popupBackground = Color(0xFF2A5B6B);

  /// Detail popup chip / button / badge fill (#25363C at 40%).
  static const Color popupFill = Color(0x6625363C);

  /// Detail popup info panel fill (#25363C at 30%).
  static const Color popupPanelFill = Color(0x4D25363C);

  /// Swipe-delete X before the deletion threshold is reached.
  static const Color swipeDeleteIdle = AppColors.white70;

  /// Swipe-delete X after the deletion threshold is reached.
  static const Color swipeDeleteArmed = AppColors.gold;

  /// Fill for missing art placeholders.
  static const Color placeholderFill = Color(0xFFBDBDBD);

  /// Border for missing art placeholders.
  static const Color placeholderBorder = Color(0xFF757575);

  /// My Home outline shared by temporary room and furniture shapes.
  static const Color myHomeOutline = Color(0xFF5A4334);

  /// Corner seam of the warm wood My Home room.
  static const Color myHomeWarmCornerLine = Color(0xFFB99773);

  /// Baseboard outline of the warm wood My Home room.
  static const Color myHomeWarmBaseboardOutline = Color(0xFF6B4728);

  /// Diagonal wood plank lines on the warm wood My Home floor.
  static const Color myHomeWarmPlankLine = Color(0xFFD19C63);

  /// My Home window sky.
  static const Color myHomeWindowSky = Color(0xFF8ED4F2);

  /// My Home window cloud.
  static const Color myHomeWindowCloud = Color(0xFFF7FBFF);

  /// My Home window frame.
  static const Color myHomeWindowFrame = Color(0xFFF3E2C4);

  /// My Home wardrobe body.
  static const Color myHomeWardrobe = Color(0xFF9A6A43);

  /// My Home wardrobe darker edge and open interior.
  static const Color myHomeWardrobeDark = Color(0xFF5E3B24);

  /// My Home wardrobe open door.
  static const Color myHomeWardrobeDoor = Color(0xFFB98255);

  /// My Home chair fill.
  static const Color myHomeChair = Color(0xFFD98B4A);

  /// My Home sofa fill.
  static const Color myHomeSofa = Color(0xFF6E9BC7);

  /// My Home TV screen.
  static const Color myHomeTvScreen = Color(0xFF2C3E50);

  /// My Home TV frame and stand.
  static const Color myHomeTvFrame = Color(0xFF4A4F57);

  /// My Home plant leaves.
  static const Color myHomePlantLeaf = Color(0xFF4F9A55);

  /// My Home plant pot.
  static const Color myHomePlantPot = Color(0xFFC86B4A);

  /// Highlight border of furniture while it is dragged.
  static const Color myHomeDragHighlight = Color(0xFFFFD54A);

  /// Faint translucent lines of the My Home placement grid.
  static const Color myHomeGridLine = Color(0x55FFFFFF);

  /// Fill of a grid cell where furniture can be placed.
  static const Color myHomeGridValidFill = Color(0x66FFE066);

  /// Fill of a grid cell already occupied by other furniture.
  static const Color myHomeGridBlockedFill = Color(0x66FF6B6B);

  /// Border of a grid cell already occupied by other furniture.
  static const Color myHomeGridBlockedBorder = Color(0xCCE53935);

  /// Warm wood theme: left wall.
  static const Color myHomeWarmLeftWall = Color(0xFFFCE6C9);

  /// Warm wood theme: right wall.
  static const Color myHomeWarmRightWall = Color(0xFFEBD0B1);

  /// Warm wood theme: floor.
  static const Color myHomeWarmFloor = Color(0xFFDFAF78);

  /// Warm wood theme: floor front edge.
  static const Color myHomeWarmFloorEdge = Color(0xFFA97849);

  /// Ocean breeze theme: left wall.
  static const Color myHomeOceanLeftWall = Color(0xFFB9DCEB);

  /// Ocean breeze theme: right wall.
  static const Color myHomeOceanRightWall = Color(0xFFA3CEE0);

  /// Ocean breeze theme: floor.
  static const Color myHomeOceanFloor = Color(0xFF7FB6CF);

  /// Ocean breeze theme: floor front edge.
  static const Color myHomeOceanFloorEdge = Color(0xFF5E97B2);

  /// Forest cabin theme: left wall.
  static const Color myHomeForestLeftWall = Color(0xFFB7C99A);

  /// Forest cabin theme: right wall.
  static const Color myHomeForestRightWall = Color(0xFFA3B786);

  /// Forest cabin theme: floor.
  static const Color myHomeForestFloor = Color(0xFF8A6B45);

  /// Forest cabin theme: floor front edge.
  static const Color myHomeForestFloorEdge = Color(0xFF6B5033);

  /// My Home drawer panel.
  static const Color myHomeDrawer = Color(0xFF50C9F4);

  /// Scrim behind the open My Home drawer.
  static const Color myHomeScrim = Color(0x33000000);

  /// Overlay button fill on My Home.
  static const Color myHomeOverlayButton = Color(0xE6FFF9EC);

  /// Wardrobe overlay main panel and selected folder tab (#2A393E).
  static const Color myHomeWardrobePanel = Color(0xFF2A393E);

  /// Wardrobe overlay unselected folder tab and close button (#53656B).
  static const Color myHomeWardrobeTabInactive = Color(0xFF53656B);

  /// Wardrobe overlay unselected filter pill (#3D4E54).
  static const Color myHomeWardrobeFilterInactive = Color(0xFF3D4E54);

  /// Wardrobe overlay item card (#46555A).
  static const Color myHomeWardrobeCard = Color(0xFF46555A);

  /// Wardrobe overlay price pill on unowned items (#233035).
  static const Color myHomeWardrobePricePill = Color(0xFF233035);

  /// Wardrobe overlay yellow accent for selection, equipped border, and badge (#FBE588).
  static const Color myHomeWardrobeAccent = Color(0xFFFBE588);

  /// Wardrobe overlay light gray text on unselected tabs and filters.
  static const Color myHomeWardrobeMutedText = Color(0xFFD5DEE1);

  /// Translucent backdrop behind the wardrobe overlay.
  static const Color myHomeWardrobeScrim = Color(0x66000000);

  /// Ochre stripe of the weapon shop awning (#D8A850).
  static const Color myHomeWeaponShopOchre = Color(0xFFD8A850);

  /// Dark brown sign on the weapon shop awning.
  static const Color myHomeWeaponShopSign = Color(0xFF4A2E1B);

  /// Red used by the weapon shop close button, deal badge, and discount badge.
  static const Color myHomeWeaponShopRed = Color(0xFFE5484D);

  /// Green button on owned weapon cards in the weapon shop.
  static const Color myHomeWeaponShopGreen = Color(0xFF3E9B57);

  /// Circular spotlight behind the weapon on the weapon level-up view.
  static const Color myHomeWeaponLevelUpSpotlight = Color(0x33FBE588);

  /// Track of the attack progress bar on the weapon level-up view.
  static const Color myHomeWeaponLevelUpBarTrack = Color(0xFF233035);

  /// Disabled level-up button when light power is insufficient or level is max.
  static const Color myHomeWeaponLevelUpDisabled = Color(0xFF53656B);

  /// Subtle shade over the warm wood right wall tile (black, alpha 0.09).
  static const Color myHomeWarmRightWallShade = Color(0x17000000);

  /// Warm wood theme: dark wood backdrop around the zoomed-out room.
  static const Color myHomeWarmBackdrop = Color(0xFF6E5442);

  /// Ocean breeze theme: muted navy backdrop around the zoomed-out room.
  static const Color myHomeOceanBackdrop = Color(0xFF3F5F70);

  /// Forest cabin theme: muted moss backdrop around the zoomed-out room.
  static const Color myHomeForestBackdrop = Color(0xFF4A5440);

  /// Warm wood theme: diorama outline.
  static const Color myHomeWarmDioramaOutline = Color(0xFF3A271A);

  /// Ocean breeze theme: diorama outline.
  static const Color myHomeOceanDioramaOutline = Color(0xFF20343F);

  /// Forest cabin theme: diorama outline.
  static const Color myHomeForestDioramaOutline = Color(0xFF262C1F);

  /// Shade over the cut wall faces and base slab of the diorama.
  static const Color myHomeDioramaShade = Color(0x33000000);

  /// Drop shadow below the diorama.
  static const Color myHomeDioramaShadow = Color(0x80000000);
}
