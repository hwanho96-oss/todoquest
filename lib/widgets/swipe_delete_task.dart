import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../state/task_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';

/// Left-swipe delete wrapper used only by the expanded task sheet.
///
/// The task bar follows a leftward drag and reveals a delete X on the right.
/// Releasing at or past [AppSpacing.swipeDeleteThresholdRatio] slides the bar
/// away and removes the task. A shorter drag, or a drag returned below that
/// threshold, snaps back without deleting.
class SwipeDeleteTask extends StatefulWidget {
  const SwipeDeleteTask({super.key, required this.task, required this.child});

  final TaskItem task;
  final Widget child;

  @override
  State<SwipeDeleteTask> createState() => _SwipeDeleteTaskState();
}

class _SwipeDeleteTaskState extends State<SwipeDeleteTask>
    with TickerProviderStateMixin {
  late final AnimationController _slide;
  late final AnimationController _pop;
  late final AnimationController _remove;
  late final Animation<double> _popScale;

  double _offset = 0;
  double _cardWidth = 1;
  double _slideFrom = 0;
  double _slideTo = 0;
  bool _armed = false;
  bool _removing = false;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: AppDurations.swipeDeleteSnapBackDuration,
    )..addListener(_onSlideTick);
    _pop = AnimationController(
      vsync: this,
      duration: AppDurations.swipeDeletePopDuration,
    );
    _remove = AnimationController(
      vsync: this,
      duration: AppDurations.swipeDeleteRemoveDuration,
    )..addListener(_onRemoveTick);
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: AppSpacing.swipeDeletePopScale,
        ).chain(CurveTween(curve: AppDurations.swipeDeletePopCurve)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: AppSpacing.swipeDeletePopScale,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
    ]).animate(_pop);
  }

  @override
  void dispose() {
    _slide.dispose();
    _pop.dispose();
    _remove.dispose();
    super.dispose();
  }

  void _onSlideTick() {
    final t = Curves.easeOut.transform(_slide.value);
    setState(() => _offset = _slideFrom + (_slideTo - _slideFrom) * t);
  }

  void _onRemoveTick() {
    final t = Curves.easeInOut.transform(_remove.value);
    setState(() => _offset = _slideFrom + (_slideTo - _slideFrom) * t);
  }

  void _setArmed(bool armed) {
    if (_armed == armed) return;
    _armed = armed;
    if (armed) {
      _pop.forward(from: 0);
    } else {
      _pop.stop();
      _pop.value = 0;
    }
  }

  void _updateArmed() {
    final ratio = _cardWidth <= 0 ? 0.0 : -_offset / _cardWidth;
    _setArmed(ratio >= AppSpacing.swipeDeleteThresholdRatio);
  }

  void _onDragStart(DragStartDetails details) {
    if (_removing) return;
    _slide.stop();
    _dragging = true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_removing || !_dragging) return;
    final maxDistance = _cardWidth * AppSpacing.swipeDeleteMaxRatio;
    setState(() {
      _offset = (_offset + (details.primaryDelta ?? 0)).clamp(-maxDistance, 0);
      _updateArmed();
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_removing || !_dragging) return;
    _dragging = false;
    if (_armed) {
      _startRemove();
    } else {
      _snapBack();
    }
  }

  void _onDragCancel() {
    if (_removing || !_dragging) return;
    _dragging = false;
    _setArmed(false);
    _snapBack();
  }

  void _snapBack() {
    _slideFrom = _offset;
    _slideTo = 0;
    _slide.forward(from: 0);
  }

  Future<void> _startRemove() async {
    _removing = true;
    _slide.stop();
    _slideFrom = _offset;
    _slideTo = -(_cardWidth + _cardWidth * AppSpacing.swipeDeleteMaxRatio);
    final state = context.read<AppState>();
    final taskId = widget.task.id;
    await _remove.forward(from: 0);
    if (!mounted) return;
    await state.deleteTask(taskId);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    _cardWidth =
        screen.width *
        (widget.task.isCompleted
            ? AppSpacing.cardCompletedWidthFactor
            : AppSpacing.cardWidthFactor);
    final listGap = screen.height * AppSpacing.cardGapExpandedFactor;
    final heightFactor = _removing
        ? 1 - Curves.easeInOut.transform(_remove.value)
        : 1.0;
    final l10n = AppLocalizations.of(context);
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor.clamp(0.0, 1.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardRight = (constraints.maxWidth + _cardWidth) / 2;
            final revealLeft = cardRight + _offset;
            return Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.deferToChild,
                  onHorizontalDragStart: _onDragStart,
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  onHorizontalDragCancel: _onDragCancel,
                  child: Transform.translate(
                    offset: Offset(_offset, 0),
                    child: widget.child,
                  ),
                ),
                // Above the card so its semantics stays reachable, clipped to
                // the strip the card has uncovered on the right.
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRect(
                      clipper: _RevealClipper(
                        left: revealLeft,
                        right: cardRight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(
                          right:
                              constraints.maxWidth - cardRight + AppSpacing.md,
                          bottom: listGap,
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ExcludeSemantics(
                            excluding: _offset == 0,
                            child: Semantics(
                              container: true,
                              child: AnimatedBuilder(
                                animation: _popScale,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _popScale.value,
                                    child: Icon(
                                      // Temporary stand-in until a delete X asset exists.
                                      Icons.close,
                                      size: AppSpacing.swipeDeleteIconSize,
                                      color: _armed
                                          ? AppColors.swipeDeleteArmed
                                          : AppColors.swipeDeleteIdle,
                                      semanticLabel: l10n.a11yRemoveItem,
                                    ),
                                  );
                                },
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
          },
        ),
      ),
    );
  }
}

/// Clips the delete icon to the strip uncovered on the right of the card.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper({required this.left, required this.right});

  final double left;
  final double right;

  @override
  Rect getClip(Size size) {
    if (left >= right) return Rect.zero;
    return Rect.fromLTRB(left, -size.height, right, size.height * 2);
  }

  @override
  bool shouldReclip(_RevealClipper oldClipper) {
    return oldClipper.left != left || oldClipper.right != right;
  }
}
