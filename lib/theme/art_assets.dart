/// Single registry for swappable art paths.
///
/// Widgets must never hard-code `assets/...` strings — always go through here.
abstract final class ArtAssets {
  static const String defaultBackgroundId = 'sky';
  static const String defaultIslandId = 'beach';

  /// Logical party-group id (anchor / state). Individual sprites are
  /// [seonghiCharacterPath], [hwanoCharacterPath], [catBeobaekCharacterPath].
  static const String defaultCharacterId = 'party';

  // Const path tokens (safe to reference from other const constructors).
  /// Portrait home sky (768×1376).
  static const String skyBackgroundPath =
      'assets/backgrounds/bg_sky_portrait.png';
  static const String cloudLayerPath = 'assets/backgrounds/cloud_layer.png';

  /// Flying dragon sprite strip (4 frames × 48×45 = 192×45).
  static const String dragonSilhouettePath =
      'assets/decorations/dragon_silhouette.png';
  static const String chapterIcon1Path = 'assets/icons/chapter_icon_1.png';
  static const String chapterIcon2Path = 'assets/icons/chapter_icon_2.png';
  static const String chapterIcon3Path = 'assets/icons/chapter_icon_3.png';
  static const String chapterIcon4Path = 'assets/icons/chapter_icon_4.png';

  // Island sheets: horizontal strips, one cell = 200×200, all layers share it.
  static const String beachIslandPath =
      'assets/islands/beach/beach_loop_24f.png';
  static const String beachCoconutL1Path =
      'assets/islands/beach/coconut_L1_38f.png';
  static const String beachCoconutL2Path =
      'assets/islands/beach/coconut_L2_38f.png';
  static const String beachCoconutR1Path =
      'assets/islands/beach/coconut_R1_38f.png';
  static const String beachCoconutR2Path =
      'assets/islands/beach/coconut_R2_38f.png';
  static const String greenIslandPath =
      'assets/islands/green/green_loop_24f.png';
  static const String greenWoodpeckerPath =
      'assets/islands/green/woodpecker_8f.png';
  static const String volcanoIslandPath =
      'assets/islands/volcano/volcano_loop_24f.png';
  static const String snowIslandPath =
      'assets/islands/snow/snow_island_baked_24f.png';
  static const String snowClimberPath =
      'assets/islands/snow/snow_climber_loop_48f.png';

  /// Snow penguin peek (30 frames). Drawn only while its event plays.
  static const String snowPenguinPeekPath =
      'assets/islands/snow/penguin_peek_30f_fullsize.png';

  static const String seonghiCharacterPath =
      'assets/characters/char_seonghi.png';
  static const String hwanoCharacterPath = 'assets/characters/char_hwano.png';
  static const String catBeobaekCharacterPath =
      'assets/characters/char_cat_beobaek.png';

  /// Male idle body (640×64, 10 blink frames). No gender setting yet.
  static const String heroMaleIdlePath =
      'assets/characters/hero/hero_m_idle_10f.png';

  /// Female idle body. Ready, but unused until a gender setting exists.
  static const String heroFemaleIdlePath =
      'assets/characters/hero/hero_f_idle_10f.png';

  /// Ground shadow (64×7). Its top edge sits at y=52 of the 64 canvas.
  static const String heroShadowPath = 'assets/characters/hero/shadow_64.png';

  /// My Home corner floor lamp (64×96).
  static const String myHomeLampCorner = 'assets/my_home/lamp_corner_64x96.png';

  /// My Home weapon rack on the left side (96×96).
  static const String myHomeWeaponRack =
      'assets/my_home/weapon_rack_left_96x96.png';

  /// My Home wooden wardrobe with closed doors (96×96).
  static const String myHomeWardrobeClosed =
      'assets/my_home/wardrobe_closed_96x96.png';

  /// My Home wardrobe door animation sheet (864×96, 9 frames of 96×96).
  static const String myHomeWardrobeSheet =
      'assets/my_home/wardrobe_open_9f_sheet.png';

  /// My Home wooden wardrobe with open doors (96×96).
  static const String myHomeWardrobeOpen =
      'assets/my_home/wardrobe_open_96x96.png';

  /// Oak floor tile for the My Home warm wood room (64×64).
  static const String myHomeFloorWoodOakPath =
      'assets/my_home/floor_wood_oak_64x64.png';

  /// Cream plaster wall tile with a bottom baseboard for the warm wood room (64×64).
  static const String myHomeWallCreamPlasterPath =
      'assets/my_home/wall_cream_plaster_64x64.png';

  /// Raised-arm body with the staff already painted. No staff item yet.
  static const String heroMaleIdleStaffPath =
      'assets/characters/hero/hero_m_idle_staff_10f_g45.png';

  /// Female raised-arm staff body. Ready, unused until a staff item exists.
  static const String heroFemaleIdleStaffPath =
      'assets/characters/hero/hero_f_idle_staff_10f_g45.png';

  /// Sword layer, already positioned on the 64 canvas.
  static const String heroWeaponSwordPath =
      'assets/characters/hero/weapon_sword_64.png';

  /// Bow layer, already positioned on the 64 canvas.
  static const String heroWeaponBowPath =
      'assets/characters/hero/weapon_bow_64.png';

  /// Male fist wrapped over the sword grip.
  static const String heroFistSwordMalePath =
      'assets/characters/hero/fist_sword_m_64.png';

  /// Female sword fist. Ready, unused until a gender setting exists.
  static const String heroFistSwordFemalePath =
      'assets/characters/hero/fist_sword_f_64.png';

  /// Male fist wrapped over the bow grip.
  static const String heroFistBowMalePath =
      'assets/characters/hero/fist_bow_m_64.png';

  /// Female bow fist. Ready, unused until a gender setting exists.
  static const String heroFistBowFemalePath =
      'assets/characters/hero/fist_bow_f_64.png';

  // dart format off
  // Attack sheets: 6 frames of 64×64. Male sheets are used; female sheets wait
  // for a gender setting. VFX sheets have 5 cells of 32×32, last cell empty.
  static const String heroAttackSwordMale = 'assets/characters/hero/attack/hero_m_attack_sword_6f.png';
  static const String heroAttackSwordFemale = 'assets/characters/hero/attack/hero_f_attack_sword_6f.png';
  static const String heroAttackStaffMale = 'assets/characters/hero/attack/hero_m_attack_staff_6f.png';
  static const String heroAttackStaffFemale = 'assets/characters/hero/attack/hero_f_attack_staff_6f.png';
  static const String heroAttackBowMale = 'assets/characters/hero/attack/hero_m_attack_bow_6f.png';
  static const String heroAttackBowFemale = 'assets/characters/hero/attack/hero_f_attack_bow_6f.png';
  static const String arrowProjectile = 'assets/characters/hero/attack/arrow_projectile.png';
  static const String vfxSwordSlashSheet = 'assets/vfx/vfx_sword_slash_sheet.png';
  static const String vfxStaffSlamSheet = 'assets/vfx/vfx_staff_slam_sheet.png';
  static const String vfxBowHitSheet = 'assets/vfx/vfx_bow_hit_sheet.png';

  // Beach monsters: skeleton 16×16 ×2, sidekick 32×32 ×8, boss 88×88 ×5, plus shadows.
  static const String beachSkeletonIdle = 'assets/monsters/beach/island1_skeleton_idle_2f.png';
  static const String beachMonkeySidekickIdle = 'assets/monsters/beach/monkey_sidekick_idle_8f.png';
  static const String beachMonkeyBossIdle = 'assets/monsters/beach/monkey_idle_5f.png';
  static const String monsterShadow16 = 'assets/monsters/shadows/shadow_16.png';
  static const String monsterShadow32 = 'assets/monsters/shadows/shadow_32.png';
  static const String monsterShadow88 = 'assets/monsters/shadows/shadow_88.png';
  // dart format on

  // Icons
  static const String iconPlusWood = 'assets/icons/icon_plus_wood.png';
  static const String tabHome = 'assets/icons/tab_home.png';
  static const String tabSocial = 'assets/icons/tab_social.png';
  static const String tabCharacter = 'assets/icons/tab_character.png';
  static const String tabAnalysis = 'assets/icons/tab_analysis.png';
  static const String tabMyHome = 'assets/icons/tab_my_home.png';
  static const String tabSettings = 'assets/icons/tab_settings.png';
  static const String iconCheckOn = 'assets/icons/icon_check_on.png';

  /// Home incomplete quest check (gray tile from the Figma cyan).
  static const String iconCheckUnchecked =
      'assets/icons/icon_check_unchecked.png';
  static const String iconBook = 'assets/icons/icon_book.png';
  static const String iconSparkleGold = 'assets/icons/icon_sparkle_gold.png';

  /// Pull-to-expand indicator on the collapsed task list (80×80).
  static const String iconPencil = 'assets/icons/icon_pencil.png';

  /// Header wordmark only (no check mark).
  static const String logoTodoquestWordmark =
      'assets/icons/logo_todoquest_wordmark.png';

  static const Map<String, String> _backgrounds = {'sky': skyBackgroundPath};

  /// Island loop sheet per id (frame 0 is the still island).
  static const Map<String, String> _islands = {
    'beach': beachIslandPath,
    'green': greenIslandPath,
    'volcano': volcanoIslandPath,
    'snow': snowIslandPath,
  };

  /// Layers always drawn over the island loop, back-to-front (looping or
  /// event-driven, see island_events.dart). Volcano has none. The snow penguin
  /// is not here: it is an event-only layer, see [islandPeekLayerPath].
  static const Map<String, List<String>> _islandLayers = {
    'beach': [
      beachCoconutL1Path,
      beachCoconutL2Path,
      beachCoconutR1Path,
      beachCoconutR2Path,
    ],
    'green': [greenWoodpeckerPath],
    'snow': [snowClimberPath],
  };

  /// Island order (= chapter 1…n). Append here when a 5th island ships.
  static const List<String> islandIds = ['beach', 'green', 'volcano', 'snow'];

  /// Old saved island ids → new ids (snow kept its name).
  static const Map<String, String> _legacyIslandIds = {
    'desert': 'beach',
    'jungle': 'green',
    'forest': 'volcano',
  };

  /// Maps a saved or legacy island id to a current one. Unknown → beach.
  static String normalizeIslandId(String? id) {
    final mapped = _legacyIslandIds[id] ?? id;
    return islandIds.contains(mapped) ? mapped! : defaultIslandId;
  }

  /// Episodes shown per chapter (progress UI only for now).
  static const int episodesPerChapter = 6;

  /// When true, [isChapterUnlocked] will enforce progression. Off for now.
  static const bool chapterLockingEnabled = false;

  /// 1-based chapter number for [islandId] (unknown → 1).
  static int chapterNumberForIsland(String islandId) {
    final index = islandIds.indexOf(normalizeIslandId(islandId));
    return index < 0 ? 1 : index + 1;
  }

  /// Island id for 1-based [chapterNumber].
  static String islandIdForChapter(int chapterNumber) {
    final index = chapterNumber - 1;
    if (index < 0 || index >= islandIds.length) return defaultIslandId;
    return islandIds[index];
  }

  /// Chapter lock gate. Always unlocked while [chapterLockingEnabled] is false.
  static bool isChapterUnlocked(int chapterNumber) {
    if (!chapterLockingEnabled) return true;
    return chapterNumber <= 1;
  }

  static const Map<int, String> _chapterIcons = {
    1: chapterIcon1Path, // beach
    2: chapterIcon2Path, // green
    3: chapterIcon3Path, // volcano
    4: chapterIcon4Path, // snow
  };

  /// Chapter pill icon for 1-based [chapterNumber]. Falls back to sparkle.
  static String chapterIcon(int chapterNumber) =>
      _chapterIcons[chapterNumber] ?? iconSparkleGold;

  /// Registered individual character sprites.
  static const Map<String, String> _characters = {
    'seonghi': seonghiCharacterPath,
    'hwano': hwanoCharacterPath,
    'cat_beobaek': catBeobaekCharacterPath,
  };

  /// Full-bleed home / shell background image for [id].
  static String background(String id) {
    return _backgrounds[id] ?? 'assets/backgrounds/$id.png';
  }

  /// Island loop sheet for [id] (legacy / unknown ids are normalized).
  static String island(String id) {
    return _islands[normalizeIslandId(id)]!;
  }

  /// Sheets to draw for [id], back-to-front: island loop, then its layers.
  static List<String> islandFramePaths(String id) {
    final normalized = normalizeIslandId(id);
    return [island(normalized), ...?_islandLayers[normalized]];
  }

  /// Event-only layer drawn above [islandFramePaths] (snow penguin), or null.
  static String? islandPeekLayerPath(String id) {
    return normalizeIslandId(id) == 'snow' ? snowPenguinPeekPath : null;
  }

  /// Character sprite for [id].
  static String character(String id) {
    return _characters[id] ?? 'assets/characters/$id.png';
  }

  /// Large home images precached before the first frame is drawn.
  static List<String> criticalStartupImages(
    String backgroundId,
    String islandId,
  ) {
    return [background(backgroundId), island(islandId)];
  }

  /// Remaining home images, precached right after the first frame.
  static List<String> deferredStartupImages() {
    return [
      cloudLayerPath,
      ..._characters.values,
      tabHome,
      tabSocial,
      tabCharacter,
      tabAnalysis,
      tabMyHome,
      tabSettings,
      iconPlusWood,
    ];
  }

  /// Character foot / anchor on the island, as fractions of island size (0–1).
  ///
  /// `(0, 0)` is the island's top-left; `(1, 1)` is bottom-right.
  static const Map<String, ArtAnchor> characterAnchorOnIsland = {
    defaultCharacterId: ArtAnchor(x: 0.50, y: 0.38),
  };

  static ArtAnchor characterAnchor(String characterId) {
    return characterAnchorOnIsland[characterId] ??
        const ArtAnchor(x: 0.50, y: 0.35);
  }
}

/// Relative position on another art piece (typically the island).
class ArtAnchor {
  const ArtAnchor({required this.x, required this.y})
    : assert(x >= 0 && x <= 1),
      assert(y >= 0 && y <= 1);

  /// Horizontal fraction of the parent width (0–1).
  final double x;

  /// Vertical fraction of the parent height (0–1).
  final double y;
}
