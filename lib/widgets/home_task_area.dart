import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../state/task_item.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../theme/art_assets.dart';
import '../theme/background_palette.dart';
import 'glass_card.dart';
import 'reward_pill.dart';
import 'safe_asset_image.dart';

/// Top home band for tasks: collapsed PageView or expanded full list.
class HomeTaskArea extends StatefulWidget {
  const HomeTaskArea({super.key, required this.palette});

  final BackgroundPalette palette;

  @override
  State<HomeTaskArea> createState() => _HomeTaskAreaState();
}

class _HomeTaskAreaState extends State<HomeTaskArea>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;
  late final PageController _pageController;
  int _pageIndex = 0;
  double _dragStartValue = 0;

  BackgroundPalette get palette => widget.palette;

  bool get _expanded => _expandController.value > 0.5;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _pageController = PageController();
  }

  @override
  void dispose() {
    _expandController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    if (_expanded) {
      _expandController.reverse();
    } else {
      _expandController.forward();
    }
  }

  void _onHandleDragStart(DragStartDetails details) {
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
    if (velocity > 400) {
      _expandController.forward();
    } else if (velocity < -400) {
      _expandController.reverse();
    } else if (_expandController.value >= 0.5) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final collapsedHeight =
            constraints.maxHeight * AppSpacing.taskAreaCollapsedHeightFactor;
        final expandedHeight = constraints.maxHeight;

        return AnimatedBuilder(
          animation: _expandController,
          builder: (context, _) {
            final height = collapsedHeight +
                (expandedHeight - collapsedHeight) * _expandController.value;

            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: GlassCard(
                    color: palette.fieldBg,
                    border: Border.all(color: palette.fieldBorder),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _expandController.value > 0.15
                              ? _ExpandedBody(palette: palette)
                              : _CollapsedBody(
                                  palette: palette,
                                  pageController: _pageController,
                                  pageIndex: _pageIndex,
                                  onPageChanged: (index) {
                                    setState(() => _pageIndex = index);
                                  },
                                ),
                        ),
                        _PanelHandle(
                          palette: palette,
                          onTap: _toggleExpanded,
                          onDragStart: _onHandleDragStart,
                          onDragUpdate: (details) => _onHandleDragUpdate(
                            details,
                            expandedHeight - collapsedHeight,
                          ),
                          onDragEnd: _onHandleDragEnd,
                        ),
                      ],
                    ),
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

class _PanelHandle extends StatelessWidget {
  const _PanelHandle({
    required this.palette,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final BackgroundPalette palette;
  final VoidCallback onTap;
  final GestureDragStartCallback onDragStart;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onVerticalDragStart: onDragStart,
      onVerticalDragUpdate: onDragUpdate,
      onVerticalDragEnd: onDragEnd,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Center(
          child: FractionallySizedBox(
            widthFactor: AppSpacing.handleWidthFactor,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.textSecondary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: const SizedBox(height: AppSpacing.handleHeight),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapsedBody extends StatelessWidget {
  const _CollapsedBody({
    required this.palette,
    required this.pageController,
    required this.pageIndex,
    required this.onPageChanged,
  });

  final BackgroundPalette palette;
  final PageController pageController;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: PageView(
            controller: pageController,
            onPageChanged: onPageChanged,
            children: [
              _RoutinePage(palette: palette),
              _AnalysisPage(palette: palette),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PageDot(active: pageIndex == 0, palette: palette),
            const SizedBox(width: AppSpacing.xs),
            _PageDot(active: pageIndex == 1, palette: palette),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(
            pageIndex == 0 ? l10n.pageRoutine : l10n.pageAnalysis,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(color: palette.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({required this.active, required this.palette});

  final bool active;
  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: AppSpacing.pageDotSize,
      height: AppSpacing.pageDotSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? palette.textPrimary : palette.textSecondary,
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({required this.palette});

  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final pending = state.routineTasksNearestFirst();
    final done = state.completedTasks;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todayProgress(state.completedCount, state.totalCount),
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ProgressBar(
            palette: palette,
            value: state.totalCount == 0
                ? 0
                : state.completedCount / state.totalCount,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              SafeAssetImage(
                assetPath: ArtAssets.iconSparkleGold,
                label: 'gold',
                width: AppSpacing.headerIconSize,
                height: AppSpacing.headerIconSize,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.goldProgress(state.gold, state.goldGoal),
                style: AppTextStyles.caption.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView(
              children: [
                ...pending.map(
                  (task) => _TaskRow(task: task, palette: palette),
                ),
                if (done.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.completedSection,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...done.map(
                    (task) => _TaskRow(task: task, palette: palette),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutinePage extends StatelessWidget {
  const _RoutinePage({required this.palette});

  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tasks = state.routineTasksNearestFirst();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          return _TaskRow(task: tasks[index], palette: palette);
        },
      ),
    );
  }
}

class _AnalysisPage extends StatelessWidget {
  const _AnalysisPage({required this.palette});

  final BackgroundPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AppState>();
    final progress = state.totalCount == 0
        ? 0.0
        : state.completedCount / state.totalCount;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todayProgress(state.completedCount, state.totalCount),
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressBar(palette: palette, value: progress),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.palette, required this.value});

  final BackgroundPalette palette;
  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: AppSpacing.sm,
        backgroundColor: palette.fieldBorder,
        color: palette.textPrimary,
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.palette});

  final TaskItem task;
  final BackgroundPalette palette;

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    return InkWell(
      onTap: () => state.toggleTaskCompleted(task.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            SafeAssetImage(
              assetPath:
                  task.isCompleted ? ArtAssets.iconCheckOn : ArtAssets.iconCheckOff,
              label: task.isCompleted ? 'check_on' : 'check_off',
              width: AppSpacing.checkIconSize,
              height: AppSpacing.checkIconSize,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                task.title,
                style: AppTextStyles.body.copyWith(
                  color: palette.textPrimary,
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Text(
              _formatTime(task.scheduledTime),
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            RewardPill(
              amount: task.goldReward,
              isCompleted: task.isCompleted,
            ),
          ],
        ),
      ),
    );
  }
}
