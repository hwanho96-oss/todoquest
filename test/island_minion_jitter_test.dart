import 'package:flutter_test/flutter_test.dart';
import 'package:todoquest/state/island_episode_roster.dart';
import 'package:todoquest/theme/art_assets.dart';

void _expectWaveRules(List<MonsterPlacement> group) {
  expect(group, hasLength(5));
  expect(group.last.foot, IslandEpisodeRoster.leaderFoot);
  final minions = [for (final m in group.take(4)) m.foot];
  for (var i = 0; i < 4; i++) {
    final base = IslandEpisodeRoster.minionFeet[i];
    expect(minions[i].dy, base.dy);
    expect((minions[i].dx - base.dx).abs(), lessThanOrEqualTo(5));
    expect(
      minions[i].dx,
      inInclusiveRange(
        IslandEpisodeRoster.minionSafeMinX,
        IslandEpisodeRoster.minionSafeMaxX,
      ),
    );
    if ((minions[i].dy - IslandEpisodeRoster.leaderFoot.dy).abs() <
        IslandEpisodeRoster.closeFootY) {
      expect(
        (minions[i].dx - IslandEpisodeRoster.leaderFoot.dx).abs(),
        greaterThanOrEqualTo(IslandEpisodeRoster.leaderMinGapX),
      );
    }
  }
  for (var i = 0; i < minions.length; i++) {
    for (var j = i + 1; j < minions.length; j++) {
      if ((minions[i].dy - minions[j].dy).abs() >=
          IslandEpisodeRoster.closeFootY) {
        continue;
      }
      expect(
        (minions[i].dx - minions[j].dx).abs(),
        greaterThanOrEqualTo(IslandEpisodeRoster.minionMinGapX),
      );
    }
  }
}

void main() {
  test('minion jitter keeps y, clamps x, and avoids overlap', () {
    for (final island in ArtAssets.islandIds) {
      for (var episode = 0; episode < 4; episode++) {
        for (var clears = 0; clears < 24; clears++) {
          _expectWaveRules(
            IslandEpisodeRoster.group(island, episode, bossClears: clears),
          );
        }
      }
    }
  });

  test('the same wave seed keeps minion feet across rebuilds', () {
    for (final island in ArtAssets.islandIds) {
      final first = IslandEpisodeRoster.group(island, 1, bossClears: 3);
      final again = IslandEpisodeRoster.group(island, 1, bossClears: 3);
      expect(
        [for (final m in first) m.foot],
        [for (final m in again) m.foot],
      );
    }
  });

  test('episode or bossClears change can rebuild minion feet', () {
    final seen = <String>{};
    for (var episode = 0; episode < 4; episode++) {
      for (var clears = 0; clears < 8; clears++) {
        seen.add(
          IslandEpisodeRoster.group(
            'beach',
            episode,
            bossClears: clears,
          ).take(4).map((m) => m.foot.dx).join(','),
        );
      }
    }
    expect(seen.length, greaterThan(1));
  });
}
