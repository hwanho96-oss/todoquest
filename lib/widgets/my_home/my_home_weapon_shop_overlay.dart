import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/shop_item.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_durations.dart';
import '../../theme/app_spacing.dart';
import '../../state/shop_catalog.dart';
import 'my_home_weapon_levelup_view.dart';
import 'my_home_weapon_shop_controls.dart';
import 'my_home_weapon_shop_header.dart';
import 'my_home_weapon_shop_sections.dart';

/// Dark slate weapon shop opened by tapping the weapon rack in My Home.
class WeaponShopOverlay extends StatefulWidget {
  const WeaponShopOverlay({
    super.key,
    required this.open,
    required this.onClose,
  });

  final bool open;
  final VoidCallback onClose;

  @override
  State<WeaponShopOverlay> createState() => _WeaponShopOverlayState();
}

class _WeaponShopOverlayState extends State<WeaponShopOverlay> {
  WeaponShopFilter _filter = WeaponShopFilter.all;
  WeaponShopMode _mode = WeaponShopMode.shop;
  String? _levelUpId;

  @override
  void didUpdateWidget(WeaponShopOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.open) _levelUpId = null;
  }

  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = _untilMidnight();
    _timer = Timer.periodic(AppDurations.myHomeWeaponShopCountdownTick, (_) {
      if (mounted) setState(() => _remaining = _untilMidnight());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _untilMidnight() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    return midnight.difference(now);
  }

  ShopItem? get _levelUpItem {
    final id = _levelUpId;
    return id == null ? null : ShopCatalog.byId(id);
  }

  String get _countdown {
    String two(int value) => value.toString().padLeft(2, '0');
    final hours = two(_remaining.inHours);
    final minutes = two(_remaining.inMinutes.remainder(60));
    final seconds = two(_remaining.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final size = MediaQuery.sizeOf(context);
    final radius = BorderRadius.circular(AppSpacing.myHomeWardrobePanelRadius);
    return Visibility(
      visible: widget.open,
      child: IgnorePointer(
        ignoring: !widget.open,
        child: AnimatedOpacity(
          opacity: widget.open ? 1 : 0,
          duration: AppDurations.myHomeDrawerDuration,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                key: const ValueKey('my_home_weapon_shop_scrim'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: const ColoredBox(color: AppColors.myHomeWardrobeScrim),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          size.height *
                          AppSpacing.myHomeWeaponShopOverlayHeightFactor,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: WeaponShopCurrencyChip(
                                lightPower: state.gold,
                              ),
                            ),
                            if (_levelUpItem == null) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Flexible(
                                child: WeaponShopLevelChip(
                                  level: state.userLevel,
                                  xpIntoLevel: state.xpIntoCurrentLevel,
                                  xpForNextLevel: state.xpForNextLevel,
                                  progress: state.levelProgress,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Flexible(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.myHomeWardrobePanel,
                              borderRadius: radius,
                            ),
                            child: ClipRRect(
                              borderRadius: radius,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  WeaponShopAwning(onClose: widget.onClose),
                                  if (_levelUpItem == null) ...[
                                    WeaponShopTabs(
                                      selected: _filter,
                                      onChanged: (filter) =>
                                          setState(() => _filter = filter),
                                    ),
                                    WeaponShopModeToggle(
                                      selected: _mode,
                                      onChanged: (mode) =>
                                          setState(() => _mode = mode),
                                    ),
                                  ],
                                  Flexible(
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.md,
                                      ),
                                      child: _levelUpItem != null
                                          ? WeaponLevelUpView(
                                              item: _levelUpItem!,
                                              onBack: () => setState(
                                                () => _levelUpId = null,
                                              ),
                                            )
                                          : WeaponShopBody(
                                              filter: _filter,
                                              mode: _mode,
                                              countdown: _countdown,
                                              onLevelUp: (id) => setState(
                                                () => _levelUpId = id,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
