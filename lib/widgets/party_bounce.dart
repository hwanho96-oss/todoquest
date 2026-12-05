import 'dart:math' as math;

import '../theme/app_durations.dart';
import '../theme/app_spacing.dart';

/// Vertical bounce offset in normalized jump units (−height…0) for progress [t].
///
/// [t] is 0…1 over [AppDurations.partyBounceDuration]. Three decaying
/// parabolas: first bounce highest, then shorter/lower like a bouncing ball.
double partyBounceOffset(double t) {
  final segments = _bounceSegments();
  final hit = _segmentAt(t, segments);
  final u = hit.localT;
  final h = hit.height;
  return -h * 4 * u * (1 - u);
}

/// Squash envelope 0…1 near landings between bounces (0 at t=0 and t=1).
double partyBounceSquashAt(double t) {
  final squash = AppSpacing.partyBounceSquash;
  if (squash <= 0) return 0;

  final segments = _bounceSegments();
  final window = AppSpacing.partyBounceSquashWindow;
  if (window <= 0 || segments.length < 2) return 0;

  // Landings between bounce i and i+1 (not start or end of the whole jump).
  var best = 0.0;
  var acc = 0.0;
  for (var i = 0; i < segments.length - 1; i++) {
    acc += segments[i].duration;
    final landingT = acc;
    final dist = (t - landingT).abs();
    final half = window * segments[i].duration;
    if (half <= 0) continue;
    final amount = (1 - dist / half).clamp(0.0, 1.0);
    best = math.max(best, amount);
  }
  return best;
}

class _BounceSegment {
  const _BounceSegment({required this.height, required this.duration});

  final double height;
  final double duration;
}

class _SegmentHit {
  const _SegmentHit({required this.height, required this.localT});

  final double height;
  final double localT;
}

List<_BounceSegment> _bounceSegments() {
  final count = AppDurations.partyBounceCount;
  final decay = AppDurations.partyBounceHeightDecay;
  final heights = List<double>.generate(
    count,
    (i) => math.pow(decay, i).toDouble(),
  );
  final raw = heights.map(math.sqrt).toList();
  final total = raw.fold<double>(0, (a, b) => a + b);
  return [
    for (var i = 0; i < count; i++)
      _BounceSegment(
        height: heights[i],
        duration: total > 0 ? raw[i] / total : 1 / count,
      ),
  ];
}

_SegmentHit _segmentAt(double t, List<_BounceSegment> segments) {
  final clamped = t.clamp(0.0, 1.0);
  var acc = 0.0;
  for (var i = 0; i < segments.length; i++) {
    final seg = segments[i];
    final end = acc + seg.duration;
    if (clamped <= end || i == segments.length - 1) {
      final u = seg.duration > 0
          ? ((clamped - acc) / seg.duration).clamp(0.0, 1.0)
          : 0.0;
      return _SegmentHit(height: seg.height, localT: u);
    }
    acc = end;
  }
  return const _SegmentHit(height: 0, localT: 0);
}
