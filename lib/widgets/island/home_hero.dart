import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/hero_weapon_kind.dart';
import '../../models/shop_category.dart';
import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../state/shop_catalog.dart';
import '../../theme/art_assets.dart';
import '../character/character_layers.dart';
import '../character/layered_character.dart';
import 'hero_attack_controller.dart';
import 'hero_attack_hero.dart';

/// The hero standing on the home island, in the shop's equipped outfit.
///
/// Same layer recipe as the shop slot; the app has no gender setting yet, so
/// the body and fists use the male sheets. Fills its parent, which should be
/// the 64 canvas at the island scale.
///
/// When [AppState.battleAttackTick] grows, the hero plays one attack with the
/// equipped weapon and then returns to the idle layers.
class HomeHero extends StatefulWidget {
  const HomeHero({super.key, required this.scale, this.onImpact});

  /// Integer multiplier from the 64 canvas to logical pixels.
  final int scale;

  /// Called at the attack impact moment.
  final VoidCallback? onImpact;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero>
    with SingleTickerProviderStateMixin {
  late final HeroAttackController _attack;
  AppState? _appState;
  int _seenTick = 0;

  @override
  void initState() {
    super.initState();
    _attack = HeroAttackController(vsync: this, onImpact: _handleImpact);
  }

  bool _registered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    if (identical(state, _appState)) return;
    _appState?.removeListener(_onAppState);
    _appState = state;
    _seenTick = state.battleAttackTick;
    state.addListener(_onAppState);
    if (!_registered) {
      _registered = true;
      state.registerBattleHero();
    }
    for (final path in [
      ArtAssets.heroAttackSwordMale,
      ArtAssets.heroAttackStaffMale,
      ArtAssets.heroAttackBowMale,
      ArtAssets.arrowProjectile,
      ArtAssets.vfxSwordSlashSheet,
      ArtAssets.vfxStaffSlamSheet,
      ArtAssets.vfxBowHitSheet,
      ArtAssets.heroShadowPath,
    ]) {
      precacheImage(AssetImage(path), context);
    }
  }

  @override
  void didUpdateWidget(HomeHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    _attack.onImpact = _handleImpact;
  }

  @override
  void dispose() {
    _appState?.removeListener(_onAppState);
    if (_registered) _appState?.unregisterBattleHero();
    _attack.dispose();
    super.dispose();
  }

  void _handleImpact() {
    _appState?.applyBattleImpact();
    widget.onImpact?.call();
  }

  void _onAppState() {
    final state = _appState;
    if (state == null || !mounted) return;
    final tick = state.battleAttackTick;
    if (tick <= _seenTick) {
      _seenTick = tick;
      return;
    }
    _seenTick = tick;
    final weaponId = state.equippedId(ShopCategory.weapon);
    _attack.start(heroWeaponKindForId(weaponId));
  }

  ShopItem? _equipped(AppState appState, ShopCategory category) {
    final id = appState.equippedId(category);
    if (id == null) return null;
    return ShopCatalog.byId(id);
  }

  /// Unequipped heroes still hold the wooden sword while idle.
  /// This display fallback does not write the saved equipment.
  ShopItem? _idleWeapon(AppState appState) {
    if (appState.equippedId(ShopCategory.weapon) == null) {
      return ShopCatalog.byId('weapon_wood_sword');
    }
    return _equipped(appState, ShopCategory.weapon);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final layers = resolveCharacterLayers(
      shadowPath: ArtAssets.heroShadowPath,
      bodySheetPath: ArtAssets.heroMaleIdlePath,
      bottom: _equipped(appState, ShopCategory.bottom),
      top: _equipped(appState, ShopCategory.top),
      weapon: _idleWeapon(appState),
    );
    return ListenableBuilder(
      listenable: _attack,
      builder: (context, _) {
        // Idle layers stay mounted so their decoded sheets survive the attack;
        // remounting would show an empty frame while they decode again.
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Offstage(
              offstage: _attack.isAttacking,
              child: LayeredCharacter(layers: layers, scale: widget.scale),
            ),
            if (_attack.isAttacking)
              HeroAttackHero(controller: _attack, scale: widget.scale),
          ],
        );
      },
    );
  }
}
