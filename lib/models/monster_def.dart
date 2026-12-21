import '../theme/app_durations.dart';
import '../theme/art_assets.dart';

part 'monster_defs.dart';

/// Sprite sheet, idle timing, foot anchor, and shadow of one monster.
class MonsterDef {
  const MonsterDef({
    required this.id,
    required this.sheet,
    required this.frameW,
    required this.frameH,
    required this.frameCount,
    required this.frameMs,
    required this.feetRow,
    required this.centerX,
    required this.shadow,
    this.shadowFrames = 1,
    this.shadowDx = 0,
    required this.shadowWidth,
    required this.shadowHeight,
  });

  final String id;
  final String sheet;
  final int frameW;
  final int frameH;
  final int frameCount;
  final int frameMs;
  final double feetRow;
  final double centerX;
  final String shadow;

  /// Cells in the shadow sheet. Only the first cell is drawn.
  final int shadowFrames;
  final double shadowDx;
  final int shadowWidth;
  final int shadowHeight;

  Duration get frameDuration => Duration(milliseconds: frameMs);
}

/// Shadow sheets shared by every island.
abstract final class MonsterShadows {
  static const String shadow16 = ArtAssets.monsterShadow16;
  static const String shadow16Float =
      'assets/monsters/shadows/shadow_16_float_4f.png';
  static const String shadow32 = ArtAssets.monsterShadow32;
  static const String shadow32Steps =
      'assets/monsters/shadows/shadow_32_3steps.png';
  static const String shadow88 = ArtAssets.monsterShadow88;

  static const int smallWidth = 16;
  static const int smallHeight = 3;
  static const int mediumWidth = 32;
  static const int mediumHeight = 5;
  static const int bossWidth = 88;
  static const int bossHeight = 14;
  static const int floatFrames = 4;
  static const int stepFrames = 3;
}

int get _groundMs => AppDurations.minionGroundIdleFrame.inMilliseconds;
int get _flyMs => AppDurations.minionFlyingIdleFrame.inMilliseconds;
int get _leaderMs => AppDurations.leaderIdleFrame.inMilliseconds;

MonsterDef _minion(
  String id,
  String sheet,
  double feetRow,
  double centerX, {
  bool flying = false,
  int frameH = 16,
}) {
  return MonsterDef(
    id: id,
    sheet: sheet,
    frameW: 16,
    frameH: frameH,
    frameCount: flying ? 4 : 2,
    frameMs: flying ? _flyMs : _groundMs,
    feetRow: feetRow,
    centerX: centerX,
    shadow: flying ? MonsterShadows.shadow16Float : MonsterShadows.shadow16,
    shadowFrames: flying ? MonsterShadows.floatFrames : 1,
    shadowWidth: MonsterShadows.smallWidth,
    shadowHeight: MonsterShadows.smallHeight,
  );
}

MonsterDef _leader(
  String id,
  String sheet,
  double feetRow,
  double centerX, {
  bool steps = false,
  double shadowDx = 0,
}) {
  return MonsterDef(
    id: id,
    sheet: sheet,
    frameW: 32,
    frameH: 32,
    frameCount: 8,
    frameMs: _leaderMs,
    feetRow: feetRow,
    centerX: centerX,
    shadow: steps ? MonsterShadows.shadow32Steps : MonsterShadows.shadow32,
    shadowFrames: steps ? MonsterShadows.stepFrames : 1,
    shadowDx: shadowDx,
    shadowWidth: MonsterShadows.mediumWidth,
    shadowHeight: MonsterShadows.mediumHeight,
  );
}

MonsterDef _boss(
  String id,
  String sheet,
  int frameCount,
  int frameMs,
  double feetRow,
  double centerX,
) {
  return MonsterDef(
    id: id,
    sheet: sheet,
    frameW: 88,
    frameH: 88,
    frameCount: frameCount,
    frameMs: frameMs,
    feetRow: feetRow,
    centerX: centerX,
    shadow: MonsterShadows.shadow88,
    shadowWidth: MonsterShadows.bossWidth,
    shadowHeight: MonsterShadows.bossHeight,
  );
}
