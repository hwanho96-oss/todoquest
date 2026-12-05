import 'package:flutter/material.dart';

import '../theme/art_assets.dart';
import 'notice_card.dart';
import 'safe_asset_image.dart';

/// Pixel-framed "memory shard" toast on the home scene (visual only).
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;

  /// Reserved for a future codex route; defaults to no-op.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NoticeCard(
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      icon: SafeAssetImage(
        assetPath: ArtAssets.iconSparkleGold,
        label: 'sparkle',
        fit: BoxFit.contain,
      ),
    );
  }
}
