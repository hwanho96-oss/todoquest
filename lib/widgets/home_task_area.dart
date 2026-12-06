import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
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

/// Top home band for tasks: collapsed PageView or expanded full list.
class HomeTaskArea extends StatefulWidget {
  const HomeTaskArea({
    super.key,
    required this.expandProgress,
  });

  /// 0 = collapsed, 1 = expanded. Updated every animation tick for HomeScreen.
  final ValueNotifier<double> expandProgress;

  @override
  State<HomeTaskArea> createState() => _HomeTaskAreaState();
}

class _HomeTaskAreaState extends State<HomeTaskArea>
    with SingleTickerProviderStateMixin {
  static const int _pageCount = 3;
  static const int _initialPage = 1;

  late final AnimationController _expandController;
  late final PageController _pageController;
  int _pageIndex = _initialPage;
  int _dotsActivityTick = 0;
  bool _pageSwiping = false;
  double _dragStartValue = 0;

  /// Settled handle placement. Updated only after expand/collapse finishes so a
  /// mid-drag rebuild does not unmount the active [GestureDetector].
  bool _handleAtBottom = false;

  /// True from drag start until the snap animation completes.
  bool _deferHandlePlacement = false;

  /// Current pull-down distance while overscrolling the collapsed list.
  double _pullDistance = 0;

  /// Farthest pull reached during the active gesture (release threshold).
  double _peakPull = 0;

  /// True after the current gesture's release has been judged once.
  bool _pullResolved = false;

  /// True while the post-threshold spinner runs before expanding.
  bool _pullSpinning = false;

  bool get _expanded => _expandController.value > 0.5;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: AppDurations.homeSheetExpandDuration,
      animationBehavior: AnimationBehavior.preserve,
    )
      ..addStatusListener(_onExpandStatus)
      ..addListener(_onExpandTick);
    _pageController = PageController(initialPage: _initialPage);
    widget.expandProgress.value = _expandController.value;
  }

  @override
  void dispose() {
    _expandController.removeStatusListener(_onExpandStatus);
    _expandController.removeListener(_onExpandTick);
    _expandController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onExpandTick() {
    widget.expandProgress.value = _expandController.value;
  }

  void _onExpandStatus(AnimationStatus status) {
    if (_deferHandlePlacement) return;
    if (status == AnimationStatus.completed) {
      if (!_handleAtBottom) setState(() => _handleAtBottom = true);
    } else if (status == AnimationStatus.dismissed) {
      if (_handleAtBottom) setState(() => _handleAtBottom = false);
    }
  }

  void _syncHandlePlacement() {
    final atBottom = _expandController.isCompleted;
    if (_handleAtBottom != atBottom) {
      setState(() => _handleAtBottom = atBottom);
    }
  }

  void _setExpandedFlag(bool value) {
    context.read<AppState>().setHomeTasksExpanded(value);
  }

  TickerFuture _animateExpand({
    Duration duration = AppDurations.homeSheetExpandDuration,
  }) {
    return _expandController.animateTo(
      1,
      duration: duration,
      curve: AppDurations.homeSheetExpandCurve,
    );
  }

  TickerFuture _animateCollapse() {
    return _expandController.animateBack(
      0,
      duration: AppDurations.homeSheetCollapseDuration,
      curve: AppDurations.homeSheetCollapseCurve,
    );
  }

  Future<void> _expandFromPull() async {
    if (_pullSpinning || _expanded) return;
    setState(() => _pullSpinning = true);
    await Future<void>.delayed(AppDurations.pullToExpandSpinDuration);
    if (!mounted) return;
    await _animateExpand();
    if (!mounted) return;
    _setExpandedFlag(true);
    setState(() {
      _pullSpinning = false;
      _pullDistance = 0;
      _peakPull = 0;
      _pullResolved = false;
    });
    _syncHandlePlacement();
  }

  void _trackPullDistance(double next) {
    if (next > _peakPull) _peakPull = next;
    if ((next - _pullDistance).abs() > 0.5) {
      setState(() => _pullDistance = next);
    }
  }

  void _resolvePullRelease() {
    if (_pullResolved || _pullSpinning || _expanded) return;
    _pullResolved = true;
    final peak = _peakPull;
    _peakPull = 0;
    if (peak >= AppSpacing.pullToExpandThreshold) {
      _expandFromPull();
    } else if (_pullDistance > 0) {
      setState(() => _pullDistance = 0);
    }
  }

  Future<void> _collapse() async {
    final tick = _animateCollapse();
    await tick;
    if (!mounted) return;
    _deferHandlePlacement = false;
    _syncHandlePlacement();
    _setExpandedFlag(false);
  }

  void _onHandleDragStart(DragStartDetails details) {
    _deferHandlePlacement = true;
    _dragStartValue = _expandController.value;
  }

  void _onHandleDragUpdate(DragUpdateDetails details, double maxExtent) {
    if (maxExtent <= 0) return;
    final delta = details.primaryDelta ?? 0;
    final next = (_dragStartValue + delta / maxExtent).clamp(0.0, 1.0);
    _expandController.value = next;
    _dragStartValue = next;
  }

  void _onHandleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final TickerFuture tick;
    const snap = AppDurations.homeSheetDragSnapDuration;
    if (velocity > 400) {
      tick = _animateExpand(duration: snap);
    } else if (velocity < -400) {
      tick = _animateCollapse();
    } else if (_expandController.value >= 0.5) {
      tick = _animateExpand(duration: snap);
    } else {
      tick = _animateCollapse();
    }

    tick.whenComplete(() {
      if (!mounted) return;
      _deferHandlePlacement = false;
      _syncHandlePlacement();
      _setExpandedFlag(_expandController.isCompleted);
    });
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
    if (_expanded || _pullSpinning) return false;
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
        final collapsedHeight = AppSpacing.collapsedTaskAreaHeight(
          screenHeight,
        ).clamp(0.0, constraints.maxHeight);
        // Cyan: sheet bottom y=776, tab bar top y=805 → 29px gap above tab bar.
        final sheetBottomInset = screenHeight *
            (AppSpacing.expandedSheetBottomGap / AppSpacing.designHeight);
        final expandedHeight = (constraints.maxHeight - sheetBottomInset)
            .clamp(0.0, constraints.maxHeight);
        final expandExtent = expandedHeight - collapsedHeight;

        return AnimatedBuilder(
          animation: _expandController,
          builder: (context, _) {
            final t = _expandController.value;
            final heightValue = collapsedHeight + expandExtent * t;
            final showExpanded = t > 0.15;

            final handle = PanelHandle(
              widthFactor: AppSpacing.handleExpandedWidthFactor,
              onTap: _collapse,
              onDragStart: _onHandleDragStart,
              onDragUpdate: (details) =>
                  _onHandleDragUpdate(details, expandExtent),
              onDragEnd: _onHandleDragEnd,
            );

            final collapsedBody = _CollapsedBody(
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
            );

            final body = AnimatedSwitcher(
              duration: AppDurations.homeSheetBodyFadeDuration,
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeOut,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              child: showExpanded
                  ? const ExpandedTasksBody(key: ValueKey<String>('expanded'))
                  : KeyedSubtree(
                      key: const ValueKey<String>('collapsed'),
                      child: collapsedBody,
                    ),
            );

            final column = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: body),
                if (t > 0 || _handleAtBottom)
                  Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: IgnorePointer(
                      ignoring: t < 0.15 && !_handleAtBottom,
                      child: handle,
                    ),
                  ),
              ],
            );

            final sheetRadius = BorderRadius.vertical(
              bottom: Radius.circular(
                AppSpacing.radiusSheetBottom * t.clamp(0.0, 1.0),
              ),
            );

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: heightValue,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: sheetRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: showExpanded ? 1 : 0,
                            duration: AppDurations.homeSheetBodyFadeDuration,
                            curve: Curves.easeOut,
                            child: GlassCard(
                              color: AppColors.sheetFill,
                              blurSigma: AppSpacing.sheetBlurSigma,
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(
                                  AppSpacing.radiusSheetBottom,
                                ),
                              ),
                              border: Border.all(
                                color: AppColors.sheetStroke,
                                width: 1,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                      column,
                    ],
                  ),
                ),
              ),
            );
          },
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
      duration: AppDurations.pullPencilScribbleDuration +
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
      final scale = AppSpacing.pullIconMinScale +
          (1 - AppSpacing.pullIconMinScale) * p;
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
