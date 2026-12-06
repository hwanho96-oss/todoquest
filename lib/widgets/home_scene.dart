import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'chapter_pill.dart';
import 'cloud_layer.dart';
import 'home_decoration_layer.dart';
import 'island_layer.dart';
import 'island_select_dim.dart';
import 'party_character_group.dart';
import 'safe_asset_image.dart';

/// Middle home scene: sky + clouds + island stage + chapter pill.
///
/// Cyan frame Y includes a 54px status bar; this widget lives inside
/// [SafeArea], so vertical placement uses (cyanY − 54) / 820 factors.
class HomeScene extends StatefulWidget {
  const HomeScene({
    super.key,
    required this.palette,
    this.backgroundId = ArtAssets.defaultBackgroundId,
    this.islandId = ArtAssets.defaultIslandId,
    this.characterId = ArtAssets.defaultCharacterId,
  });

  final BackgroundPalette palette;
  final String backgroundId;
  final String islandId;

  /// Kept for API compatibility; home scene always draws the party sprites.
  final String characterId;

  @override
  State<HomeScene> createState() => _HomeSceneState();
}

class _HomeSceneState extends State<HomeScene> {
  PageController? _pageController;
  int _previewIndex = 0;
  late AppState _appState;

  /// Root-overlay layer: the single full-screen dim plus the lit stage.
  final OverlayPortalController _spotlightController =
      OverlayPortalController();

  /// Ties the lifted stage to its in-scene slot.
  final LayerLink _stageLink = LayerLink();

  /// Keeps island / party / chevron state when moving into the overlay.
  final GlobalKey _stageKey = GlobalKey();

  /// Stage stays lifted until the dim has fully faded out.
  bool _stageLifted = false;

  @override
  void initState() {
    super.initState();
    _spotlightController.show();
  }

  void _onDimFadeEnd() {
    if (!mounted || _appState.islandSelecting || !_stageLifted) return;
    setState(() => _stageLifted = false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _appState = context.read<AppState>();
  }

  @override
  void dispose() {
    if (_appState.islandSelecting) {
      _appState.setIslandSelecting(false);
    }
    _pageController?.dispose();
    super.dispose();
  }

  void _enterSelection(AppState state) {
    final index = ArtAssets.islandIds.indexOf(state.islandId);
    _previewIndex = index < 0 ? 0 : index;
    _pageController?.dispose();
    _pageController = PageController(initialPage: _previewIndex);
    HapticFeedback.mediumImpact();
    state.setIslandSelecting(true);
  }

  void _onPageChanged(AppState state, int index) {
    _previewIndex = index;
    state.setIslandSelectPreviewId(ArtAssets.islandIds[index]);
  }

  Future<void> _animateTo(AppState state, int index) async {
    final controller = _pageController;
    if (controller == null) return;
    if (index < 0 || index >= ArtAssets.islandIds.length) return;
    await controller.animateToPage(
      index,
      duration: AppDurations.islandSlideDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final selecting = state.islandSelecting;
    if (selecting) _stageLifted = true;
    final displayIslandId = selecting
        ? state.islandSelectPreviewId
        : widget.islandId;
    final chapterNumber = ArtAssets.chapterNumberForIsland(displayIslandId);
    final backgroundPath =
        widget.palette.imageAsset ?? ArtAssets.background(widget.backgroundId);
    final taskCompletedTick = context.select<AppState, int>(
      (s) => s.taskCompletedTick,
    );

    return ColoredBox(
      color: widget.palette.screenBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          double lx(double factor) => w * factor;
          double ly(double safeTopFactor) => h * safeTopFactor;
          double lw(double factor) => w * factor;
          double lh(double safeHeightFactor) => h * safeHeightFactor;

          final partyPosition = Offset(
            lx(AppSpacing.partyLeftFactor),
            ly(AppSpacing.partyTopSafeFactor),
          );
          final partyWidth = lw(AppSpacing.partyWidthFactor);
          final partyHeight = lh(AppSpacing.partyHeightSafeFactor);
          final islandW = lw(AppSpacing.islandGroupWidthFactor);
          final islandH = lh(AppSpacing.islandGroupHeightSafeFactor);
          final chevronSize = lw(AppSpacing.islandChevronSizeFactor);
          final islandLeft = lx(AppSpacing.islandGroupLeftFactor);
          final islandTop = ly(AppSpacing.islandGroupTopSafeFactor);
          // Keep scale origin on the island center when PageView is full-bleed.
          final selectAlignX = ((islandLeft + islandW / 2) / w) * 2 - 1;

          Widget islandImage(String id) {
            return SafeAssetImage(
              assetPath: ArtAssets.island(id),
              label: id,
              fit: BoxFit.contain,
              width: islandW,
              height: islandH,
            );
          }

          Widget islandSprite() {
            if (selecting) {
              return PageView.builder(
                controller: _pageController,
                clipBehavior: Clip.none,
                itemCount: ArtAssets.islandIds.length,
                onPageChanged: (i) => _onPageChanged(state, i),
                itemBuilder: (context, index) {
                  final id = ArtAssets.islandIds[index];
                  return Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: islandLeft,
                        top: 0,
                        width: islandW,
                        height: islandH,
                        child: islandImage(id),
                      ),
                    ],
                  );
                },
              );
            }
            return islandImage(displayIslandId);
          }

          final stage = KeyedSubtree(
            key: _stageKey,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // e. Island + party (bob together)
                IslandLayer(
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: selecting ? 0 : islandLeft,
                        top: islandTop,
                        width: selecting ? w : islandW,
                        height: islandH,
                        child: AnimatedScale(
                          scale: selecting ? AppSpacing.islandSelectedScale : 1,
                          duration: AppDurations.islandSelectScaleDuration,
                          curve: Curves.easeOutCubic,
                          alignment: selecting
                              ? Alignment(selectAlignX, 0)
                              : Alignment.center,
                          child: islandSprite(),
                        ),
                      ),
                      PartyCharacterGroup(
                        position: partyPosition,
                        width: partyWidth,
                        height: partyHeight,
                        nameSeonghi: l10n.characterTagSeonghi,
                        nameHwano: l10n.characterTagHwano,
                        nameBeobaek: l10n.characterTagBeobaek,
                        taskCompletedTick: taskCompletedTick,
                        ignorePointers: selecting,
                      ),
                    ],
                  ),
                ),
                // Selection chevrons stay fixed (outside bob)
                if (selecting) ...[
                  Positioned(
                    left: islandLeft,
                    top: islandTop,
                    width: chevronSize,
                    height: islandH,
                    child: _IslandChevron(
                      icon: Icons.chevron_left,
                      size: chevronSize,
                      enabled: _previewIndex > 0,
                      onTap: () => _animateTo(state, _previewIndex - 1),
                    ),
                  ),
                  Positioned(
                    left: islandLeft + islandW - chevronSize,
                    top: islandTop,
                    width: chevronSize,
                    height: islandH,
                    child: _IslandChevron(
                      icon: Icons.chevron_right,
                      size: chevronSize,
                      enabled: _previewIndex < ArtAssets.islandIds.length - 1,
                      onTap: () => _animateTo(state, _previewIndex + 1),
                    ),
                  ),
                ],
              ],
            ),
          );

          return OverlayPortal(
            controller: _spotlightController,
            overlayLocation: OverlayChildLocation.rootOverlay,
            overlayChildBuilder: (context) => Stack(
              fit: StackFit.expand,
              children: [
                // Single full-screen dim (status bar → tab bar, edge to edge)
                IslandSelectDim(
                  visible: selecting,
                  absorbPointers: true,
                  onEnd: _onDimFadeEnd,
                ),
                if (_stageLifted)
                  Positioned(
                    left: 0,
                    top: 0,
                    width: w,
                    height: h,
                    child: CompositedTransformFollower(
                      link: _stageLink,
                      showWhenUnlinked: false,
                      child: stage,
                    ),
                  ),
                _IslandSelectDoneButton(
                  visible: selecting,
                  onPressed: state.confirmIslandSelection,
                ),
              ],
            ),
            child: RawGestureDetector(
              behavior: HitTestBehavior.translucent,
              gestures: selecting
                  ? const <Type, GestureRecognizerFactory>{}
                  : <Type, GestureRecognizerFactory>{
                      LongPressGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            LongPressGestureRecognizer
                          >(
                            () => LongPressGestureRecognizer(
                              duration: AppDurations.islandSelectHoldDuration,
                            ),
                            (instance) {
                              instance.onLongPress = () =>
                                  _enterSelection(state);
                            },
                          ),
                    },
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  // b. Sky
                  SafeAssetImage(
                    assetPath: backgroundPath,
                    label: widget.backgroundId,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  // c. Far clouds
                  const CloudLayer(
                    durationFactor: AppDurations.cloudFarDurationFactor,
                    opacity: AppSpacing.cloudFarOpacity,
                  ),
                  // d. Decorations (dragon between far / near clouds)
                  const HomeDecorationLayer(),
                  // c. Near clouds
                  const CloudLayer(opacity: AppSpacing.cloudNearOpacity),
                  // f. Chapter pill
                  Positioned(
                    left: lx(AppSpacing.chapterLeftFactor),
                    top: ly(AppSpacing.chapterTopSafeFactor),
                    width: lw(AppSpacing.chapterWidthFactor),
                    height: lh(AppSpacing.chapterHeightSafeFactor),
                    child: ChapterPill(
                      chapterNumber: chapterNumber,
                      title: l10n.chapterTitle(chapterNumber),
                      subtitle: l10n.chapterEpisodeSub(
                        1,
                        ArtAssets.episodesPerChapter,
                      ),
                    ),
                  ),
                  // e. Island stage slot; drawn above the dim while lifted
                  Positioned.fill(
                    child: CompositedTransformTarget(
                      link: _stageLink,
                      child: _stageLifted ? const SizedBox.expand() : stage,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IslandSelectDoneButton extends StatelessWidget {
  const _IslandSelectDoneButton({
    required this.visible,
    required this.onPressed,
  });

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Injected by MainShell: floating tab bar + bottom gap (+ device safe).
    final tabOccupied = MediaQuery.paddingOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: tabOccupied + AppSpacing.islandSelectDoneBottomGap,
          child: IgnorePointer(
            ignoring: !visible,
            child: AnimatedSlide(
              offset: visible ? Offset.zero : const Offset(0, 1.4),
              duration: visible
                  ? AppDurations.islandDoneBounceDuration
                  : AppDurations.islandDoneHideDuration,
              curve: visible
                  ? AppDurations.islandDoneBounceCurve
                  : Curves.easeIn,
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: visible
                    ? AppDurations.islandDoneBounceDuration
                    : AppDurations.islandDoneHideDuration,
                child: Center(
                  child: Material(
                    color: AppColors.toastBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    child: InkWell(
                      onTap: visible ? onPressed : null,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusCard,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.islandSelectDonePaddingH,
                          vertical: AppSpacing.islandSelectDonePaddingV,
                        ),
                        child: Text(
                          l10n.islandSelectDone,
                          style: AppTextStyles.chapterTitle.copyWith(
                            color: AppColors.goldHi,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IslandChevron extends StatelessWidget {
  const _IslandChevron({
    required this.icon,
    required this.size,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Opacity(
        opacity: enabled ? 1 : AppSpacing.islandChevronDisabledOpacity,
        child: IconButton(
          onPressed: enabled ? onTap : null,
          iconSize: size,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(width: size, height: size),
          icon: Icon(icon, color: AppColors.white),
        ),
      ),
    );
  }
}
