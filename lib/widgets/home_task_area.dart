import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';
import '../theme/art_assets.dart';
import 'glass_card.dart';
import 'page_dots.dart';
import 'panel_handle.dart';
import 'safe_asset_image.dart';
import 'task_pages/all_tasks_page.dart';
import 'task_pages/analysis_page.dart';
import 'task_pages/expanded_tasks_body.dart';
import 'task_pages/tasks_page.dart';

/// Collapsed home task band. Pulling down past the threshold starts
/// [expandController]; the expanded list itself is drawn by [HomeTaskSheet].
class HomeTaskArea extends StatefulWidget {
  const HomeTaskArea({super.key, required this.expandController});

  /// 0 = collapsed, 1 = expanded. Owned by HomeScreen.
  final AnimationController expandController;

  @override
  State<HomeTaskArea> createState() => _HomeTaskAreaState();
}

class _HomeTaskAreaState extends State<HomeTaskArea> {
  static const int _pageCount = 3;
  static const int _initialPage = 1;

  late final PageController _pageController;
  int _pageIndex = _initialPage;
  int _dotsActivityTick = 0;
  bool _pageSwiping = false;

  /// Current pull-down distance while overscrolling the collapsed list.
  double _pullDistance = 0;

  /// Farthest pull reached during the active gesture (release threshold).
  double _peakPull = 0;

  /// True after the current gesture's release has been judged once.
  bool _pullResolved = false;

  /// True while the post-threshold spinner runs before expanding.
  bool _pullSpinning = false;

  bool get _sheetOpen => widget.expandController.value > 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _expandFromPull() async {
    if (_pullSpinning || _sheetOpen) return;
    setState(() => _pullSpinning = true);
    await Future<void>.delayed(AppDurations.pullToExpandSpinDuration);
    if (!mounted) return;
    setState(() {
      _pullSpinning = false;
      _pullDistance = 0;
      _peakPull = 0;
      _pullResolved = false;
    });
    widget.expandController.animateTo(
      1,
      duration: AppDurations.homeSheetExpandDuration,
      curve: AppDurations.homeSheetExpandCurve,
    );
  }

  void _trackPullDistance(double next) {
    if (next > _peakPull) _peakPull = next;
    if ((next - _pullDistance).abs() > 0.5) {
      setState(() => _pullDistance = next);
    }
  }

  void _resolvePullRelease() {
    if (_pullResolved || _pullSpinning || _sheetOpen) return;
    _pullResolved = true;
    final peak = _peakPull;
    _peakPull = 0;
    if (peak >= AppSpacing.pullToExpandThreshold) {
      _expandFromPull();
    } else if (_pullDistance > 0) {
      setState(() => _pullDistance = 0);
    }
  }

  void _onPageSwipeStart() {
    setState(() {
      _pageSwiping = true;
      _dotsActivityTick++;
    });
  }

  void _onPageSwipeEnd() {
    setState(() {
      _pageSwiping = false;
      _dotsActivityTick++;
    });
  }

  bool _onCollapsedScrollNotification(ScrollNotification notification) {
    if (_sheetOpen || _pullSpinning) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      final pixels = notification.metrics.pixels;
      if (notification.dragDetails != null) {
        // Finger still down — track distance; do not judge yet.
        _pullResolved = false;
        if (pixels < 0) {
          _trackPullDistance(-pixels);
        }
      } else {
        // First update after release (dragDetails == null): judge peak pull.
        if (pixels < 0) {
          _trackPullDistance(-pixels);
        }
        _resolvePullRelease();
      }
    } else if (notification is OverscrollNotification) {
      if (notification.overscroll < 0) {
        _pullResolved = false;
        _trackPullDistance(_pullDistance - notification.overscroll);
      }
    } else if (notification is ScrollEndNotification) {
      // Safety net if no null-dragDetails update arrived.
      _resolvePullRelease();
    }

    return false;
  }

  String _pageLabel(AppLocalizations l10n, int index) {
    switch (index) {
      case 0:
        return l10n.pageAll;
      case 1:
        return l10n.pageTasks;
      default:
        return l10n.pageAnalysis;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final collapsedHeight = AppSpacing.collapsedTaskAreaHeight(screenHeight)
            .clamp(0.0, constraints.maxHeight);

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: collapsedHeight,
            width: double.infinity,
            child: _CollapsedBody(
              pageController: _pageController,
              pageIndex: _pageIndex,
              pageCount: _pageCount,
              pageLabel: _pageLabel(l10n, _pageIndex),
              dotsActivityTick: _dotsActivityTick,
              isPageSwiping: _pageSwiping,
              pullDistance: _pullDistance,
              pullSpinning: _pullSpinning,
              onPageChanged: (index) {
                setState(() => _pageIndex = index);
              },
              onPageSwipeStart: _onPageSwipeStart,
              onPageSwipeEnd: _onPageSwipeEnd,
              onScrollNotification: _onCollapsedScrollNotification,
            ),
          ),
        );
      },
    );
  }
}

/// Fullscreen task sheet that drops from the screen top like a notification
/// shade. Its top edge stays at y=0; only the bottom edge travels
/// ([fullHeight] × controller value). Content is laid out at full size and
/// clipped, so it is revealed like a curtain.
class HomeTaskSheet extends StatefulWidget {
  const HomeTaskSheet({
    super.key,
    required this.controller,
    required this.fullHeight,
    required this.topInset,
  });

  final AnimationController controller;

  /// Sheet height when fully expanded (from y=0).
  final double fullHeight;

  /// Status-bar height kept as inner padding so content is not covered.
  final double topInset;

  @override
  State<HomeTaskSheet> createState() => _HomeTaskSheetState();
}

class _HomeTaskSheetState extends State<HomeTaskSheet> {
  /// Keeps the sheet (and its handle detector) mounted while a drag is active
  /// even if the value touches 0.
  bool _dragging = false;

  void _collapse() {
    widget.controller.animateBack(
      0,
      duration: AppDurations.homeSheetCollapseDuration,
      curve: AppDurations.homeSheetCollapseCurve,
    );
  }

  void _onDragStart(DragStartDetails details) {
    widget.controller.stop();
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.fullHeight <= 0) return;
    final delta = details.primaryDelta ?? 0;
    widget.controller.value =
        (widget.controller.value + delta / widget.fullHeight).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    setState(() => _dragging = false);
    final velocity = details.primaryVelocity ?? 0;
    final bool open;
    if (velocity > 400) {
      open = true;
    } else if (velocity < -400) {
      open = false;
    } else {
      open = widget.controller.value >= 0.5;
    }
    if (open) {
      widget.controller.animateTo(
        1,
        duration: AppDurations.homeSheetDragSnapDuration,
        curve: AppDurations.homeSheetExpandCurve,
      );
    } else {
      _collapse();
    }
  }

  @override
  Widget build(BuildContext context) {
    const handleBlockHeight =
        AppSpacing.handleHeight + AppSpacing.handleHitPadding * 2;
    const radius = BorderRadius.vertical(
      bottom: Radius.circular(AppSpacing.radiusSheetBottom),
    );
    final contentHeight =
        (widget.fullHeight - widget.topInset - handleBlockHeight).clamp(
          0.0,
          widget.fullHeight,
        );

    final content = Padding(
      padding: EdgeInsets.only(top: widget.topInset),
      child: SizedBox(
        height: contentHeight,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: const ExpandedTasksBody(),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: widget.controller,
      child: content,
      builder: (context, child) {
        final t = widget.controller.value;
        if (t <= 0 && !_dragging) return const SizedBox.shrink();

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            height: widget.fullHeight * t,
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: GlassCard(
                        color: AppColors.sheetFill,
                        blurSigma: AppSpacing.sheetBlurSigma,
                        borderRadius: radius,
                        border: Border.all(
                          color: AppColors.sheetStroke,
                          width: 1,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: widget.topInset + contentHeight,
                    child: child!,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: PanelHandle(
                      widthFactor: AppSpacing.handleExpandedWidthFactor,
                      onTap: _collapse,
                      onDragStart: _onDragStart,
                      onDragUpdate: _onDragUpdate,
                      onDragEnd: _onDragEnd,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CollapsedBody extends StatelessWidget {
  const _CollapsedBody({
    required this.pageController,
    required this.pageIndex,
    required this.pageCount,
    required this.pageLabel,
    required this.dotsActivityTick,
    required this.isPageSwiping,
    required this.pullDistance,
    required this.pullSpinning,
    required this.onPageChanged,
    required this.onPageSwipeStart,
    required this.onPageSwipeEnd,
    required this.onScrollNotification,
  });

  final PageController pageController;
  final int pageIndex;
  final int pageCount;
  final String pageLabel;
  final int dotsActivityTick;
  final bool isPageSwiping;
  final double pullDistance;
  final bool pullSpinning;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPageSwipeStart;
  final VoidCallback onPageSwipeEnd;
  final NotificationListenerCallback<ScrollNotification> onScrollNotification;

  @override
  Widget build(BuildContext context) {
    final threshold = AppSpacing.pullToExpandThreshold;
    final pullProgress = (pullDistance / threshold).clamp(0.0, 1.0);
    final showPencil = pullSpinning || pullDistance > 0;
    final pencilSize =
        MediaQuery.sizeOf(context).width * AppSpacing.pullIconSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  notification.metrics.axis == Axis.horizontal) {
                if (notification is ScrollStartNotification) {
                  onPageSwipeStart();
                } else if (notification is ScrollEndNotification) {
                  onPageSwipeEnd();
                }
                return false;
              }
              return onScrollNotification(notification);
            },
            child: Stack(
              children: [
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: PageView(
                    controller: pageController,
                    onPageChanged: onPageChanged,
                    children: const [
                      AllTasksPage(),
                      TasksPage(),
                      AnalysisPage(),
                    ],
                  ),
                ),
                if (showPencil)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: SizedBox(
                        // Keep full threshold height while scribbling so the
                        // spring-back does not collapse the indicator.
                        height: pullSpinning
                            ? threshold
                            : threshold * pullProgress.clamp(0.35, 1.0),
                        child: Center(
                          child: _PullPencil(
                            progress: pullProgress,
                            scribbling: pullSpinning,
                            size: pencilSize,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        PageDots(
          count: pageCount,
          index: pageIndex,
          label: pageLabel,
          activityTick: dotsActivityTick,
          isSwiping: isPageSwiping,
        ),
      ],
    );
  }
}

/// Pull-to-expand pencil: fades / grows with [progress], then scribbles
/// side to side and fades out once [scribbling] starts.
class _PullPencil extends StatefulWidget {
  const _PullPencil({
    required this.progress,
    required this.scribbling,
    required this.size,
  });

  final double progress;
  final bool scribbling;
  final double size;

  @override
  State<_PullPencil> createState() => _PullPencilState();
}

class _PullPencilState extends State<_PullPencil>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static final double _scribbleShare =
      AppDurations.pullPencilScribbleDuration.inMilliseconds /
      (AppDurations.pullPencilScribbleDuration +
              AppDurations.pullPencilFadeDuration)
          .inMilliseconds;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration:
          AppDurations.pullPencilScribbleDuration +
          AppDurations.pullPencilFadeDuration,
      animationBehavior: AnimationBehavior.preserve,
    );
    if (widget.scribbling) _controller.forward();
  }

  @override
  void didUpdateWidget(_PullPencil oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scribbling && !oldWidget.scribbling) {
      _controller.forward(from: 0);
    } else if (!widget.scribbling && oldWidget.scribbling) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = SafeAssetImage(
      assetPath: ArtAssets.iconPencil,
      label: 'pencil',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
    );

    if (!widget.scribbling) {
      final p = widget.progress.clamp(0.0, 1.0);
      if (p <= 0) return const SizedBox.shrink();
      final scale =
          AppSpacing.pullIconMinScale + (1 - AppSpacing.pullIconMinScale) * p;
      return Opacity(
        opacity: p,
        child: Transform.scale(scale: scale, child: icon),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      child: icon,
      builder: (context, child) {
        final v = _controller.value;
        if (v >= 1) return const SizedBox.shrink();
        final scribbleT = (v / _scribbleShare).clamp(0.0, 1.0);
        final fadeT = _scribbleShare >= 1
            ? 0.0
            : ((v - _scribbleShare) / (1 - _scribbleShare)).clamp(0.0, 1.0);
        final wave = math.sin(
          scribbleT * math.pi * 2 * AppDurations.pullPencilScribbleCount,
        );
        return Opacity(
          opacity: 1 - fadeT,
          child: Transform.translate(
            offset: Offset(
              wave * widget.size * AppSpacing.pullPencilScribbleShiftFactor,
              0,
            ),
            child: Transform.rotate(
              angle: wave * AppSpacing.pullPencilScribbleAngle,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
