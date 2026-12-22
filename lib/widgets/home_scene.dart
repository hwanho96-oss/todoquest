import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'chapter_pill.dart';
import 'cloud_layer.dart';
import 'home_decoration_layer.dart';
import 'island/island_select_controls.dart';
import 'island/island_stage.dart';
import 'island_layer.dart';
import 'island_select_dim.dart';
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

  /// Kept for API compatibility; the home scene now draws the hero instead.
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

  /// Keeps island / hero / chevron state when moving into the overlay.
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
    final index = ArtAssets.islandIds.indexOf(
      ArtAssets.normalizeIslandId(state.islandId),
    );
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

          final chevronSize = lw(AppSpacing.islandChevronSizeFactor);
          final chevronEdge = lx(AppSpacing.islandChevronEdgeFactor);
          final stageTop = ly(AppSpacing.islandStageTopSafeFactor);

          // Full-width row; the 400×400 stage sits at its horizontal center,
          // so the scale origin stays on the island while selecting.
          Widget islandSprite() {
            if (selecting) {
              return PageView.builder(
                controller: _pageController,
                clipBehavior: Clip.none,
                itemCount: ArtAssets.islandIds.length,
                onPageChanged: (i) => _onPageChanged(state, i),
                itemBuilder: (context, index) => Center(
                  child: IslandStage(islandId: ArtAssets.islandIds[index]),
                ),
              );
            }
            return Center(child: IslandStage(islandId: displayIslandId));
          }

          final stage = KeyedSubtree(
            key: _stageKey,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // e. Island + hero (bob together)
                IslandLayer(
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        top: stageTop,
                        width: w,
                        height: AppSpacing.islandStageSize,
                        child: AnimatedScale(
                          scale: selecting ? AppSpacing.islandSelectedScale : 1,
                          duration: AppDurations.islandSelectScaleDuration,
                          curve: Curves.easeOutCubic,
                          child: islandSprite(),
                        ),
                      ),
                    ],
                  ),
                ),
                // Selection chevrons stay fixed (outside bob)
                if (selecting)
                  Positioned(
                    left: chevronEdge,
                    right: chevronEdge,
                    top: stageTop,
                    height: AppSpacing.islandStageSize,
                    child: IslandChevronRow(
                      size: chevronSize,
                      canGoBack: _previewIndex > 0,
                      canGoForward:
                          _previewIndex < ArtAssets.islandIds.length - 1,
                      onBack: () => _animateTo(state, _previewIndex - 1),
                      onForward: () => _animateTo(state, _previewIndex + 1),
                    ),
                  ),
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
                IslandSelectDoneButton(
                  visible: selecting,
                  onPressed: state.confirmIslandSelection,
                ),
              ],
            ),
            child: RawGestureDetector(
              behavior: HitTestBehavior.translucent,
              gestures: selecting
                  ? const <Type, GestureRecognizerFactory>{}
                  : islandLongPressGestures(() => _enterSelection(state)),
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
                        state.islandEpisode(state.islandId) + 1,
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
