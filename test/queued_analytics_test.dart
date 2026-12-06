import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/analytics/analytics_service.dart';

class _RecordingAnalytics extends AnalyticsService {
  final List<String> calls = [];

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {
    calls.add('event:$name');
  }

  @override
  void logScreenView(String screenName) => calls.add('screen:$screenName');
}

void main() {
  test('events before attach are flushed in order, then delegated', () {
    final queued = QueuedAnalyticsService();
    queued.logEvent('a');
    queued.logScreenView('home');
    queued.logEvent('b');

    final sink = _RecordingAnalytics();
    queued.attach(sink);
    expect(sink.calls, ['event:a', 'screen:home', 'event:b']);
    expect(queued.queuedCount, 0);

    queued.logEvent('c');
    expect(sink.calls.last, 'event:c');
  });

  test('queue keeps at most maxQueued events', () {
    final queued = QueuedAnalyticsService();
    for (var i = 0; i < QueuedAnalyticsService.maxQueued + 10; i++) {
      queued.logEvent('e$i');
    }
    expect(queued.queuedCount, QueuedAnalyticsService.maxQueued);

    final sink = _RecordingAnalytics();
    queued.attach(sink);
    expect(sink.calls.length, QueuedAnalyticsService.maxQueued);
    expect(sink.calls.first, 'event:e0');
  });

  test('discard drops the queue and ignores later events', () {
    final queued = QueuedAnalyticsService();
    queued.logEvent('a');
    queued.discard();
    expect(queued.queuedCount, 0);

    final late = _RecordingAnalytics();
    queued.attach(late);
    queued.logEvent('b');
    expect(late.calls, isEmpty);
  });
}
