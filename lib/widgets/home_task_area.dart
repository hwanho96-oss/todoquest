import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import 'page_dots.dart';
import 'panel_handle.dart';
import 'task_pages/all_tasks_page.dart';
import 'task_pages/analysis_page.dart';
import 'task_pages/expanded_tasks_body.dart';
import 'task_pages/tasks_page.dart';

/// Top home band for tasks: collapsed PageView or expanded full list.
class HomeTaskArea extends StatefulWidget {
  const HomeTaskArea({super.key});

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
  double _dragStartValue = 0;

  /// Settled handle placement. Updated only after expand/collapse finishes so a
  /// mid-drag rebuild does not unmount the active [GestureDetector].
  bool _handleAtBottom = false;

  /// True from drag start until the snap animation completes.
  bool _deferHandlePlacement = false;

  bool get _expanded => _expandController.value > 0.5;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addStatusListener(_onExpandStatus);
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _expandController.removeStatusListener(_onExpandStatus);
    _expandController.dispose();
    _pageController.dispose();
    super.dispose();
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

  void _toggleExpanded() {
    if (_expanded) {
      _expandController.reverse();
    } else {
      _expandController.forward();
    }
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
    if (velocity > 400) {
      tick = _expandController.forward();
    } else if (velocity < -400) {
      tick = _expandController.reverse();
    } else if (_expandController.value >= 0.5) {
      tick = _expandController.forward();
    } else {
      tick = _expandController.reverse();
    }

    tick.whenComplete(() {
      if (!mounted) return;
      _deferHandlePlacement = false;
      _syncHandlePlacement();
    });
  }

  void _bumpDotsActivity() {
    setState(() => _dotsActivityTick++);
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
    final handleTopGap =
        screenHeight * AppSpacing.handleCollapsedTopGapFactor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final collapsedHeight = AppSpacing.collapsedTaskAreaHeight(
          screenHeight,
        ).clamp(0.0, constraints.maxHeight);
        final expandedHeight = constraints.maxHeight;
        final expandExtent = expandedHeight - collapsedHeight;

        return AnimatedBuilder(
          animation: _expandController,
          builder: (context, _) {
            final t = _expandController.value;
            final heightValue = collapsedHeight + expandExtent * t;
            final showExpanded = t > 0.15;

            final handle = PanelHandle(
              widthFactor: _handleAtBottom
                  ? AppSpacing.handleExpandedWidthFactor
                  : AppSpacing.handleCollapsedWidthFactor,
              onTap: _toggleExpanded,
              onDragStart: _onHandleDragStart,
              onDragUpdate: (details) =>
                  _onHandleDragUpdate(details, expandExtent),
              onDragEnd: _onHandleDragEnd,
            );

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: heightValue,
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_handleAtBottom) ...[
                      SizedBox(height: handleTopGap),
                      handle,
                    ],
                    Expanded(
                      child: showExpanded
                          ? const ExpandedTasksBody()
                          : _CollapsedBody(
                              pageController: _pageController,
                              pageIndex: _pageIndex,
                              pageCount: _pageCount,
                              pageLabel: _pageLabel(l10n, _pageIndex),
                              dotsActivityTick: _dotsActivityTick,
                              onPageChanged: (index) {
                                setState(() => _pageIndex = index);
                              },
                              onSwipeActivity: _bumpDotsActivity,
                            ),
                    ),
                    if (_handleAtBottom) handle,
                  ],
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
    required this.onPageChanged,
    required this.onSwipeActivity,
  });

  final PageController pageController;
  final int pageIndex;
  final int pageCount;
  final String pageLabel;
  final int dotsActivityTick;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onSwipeActivity;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth != 0) return false;
              if (notification.metrics.axis != Axis.horizontal) {
                return false;
              }
              if (notification is ScrollStartNotification ||
                  notification is ScrollEndNotification) {
                onSwipeActivity();
              }
              return false;
            },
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
        ),
        PageDots(
          count: pageCount,
          index: pageIndex,
          label: pageLabel,
          activityTick: dotsActivityTick,
        ),
      ],
    );
  }
}
