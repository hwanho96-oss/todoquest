import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'my_home_character_controller.dart';

/// AUTO badge shown at the top right while the character moves on its own.
class MyHomeAutoBadge extends StatelessWidget {
  const MyHomeAutoBadge({super.key, required this.character});

  final MyHomeCharacterController character;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: character,
      builder: (context, _) {
        if (!character.isAutoMode) return const SizedBox.shrink();
        return Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.myHomeTopButtonHeight + AppSpacing.lg,
                  right: AppSpacing.md,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.myHomeOverlayButton,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                  ),
                  child: SizedBox(
                    height: AppSpacing.myHomeAutoBadgeHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Center(
                        child: Text(
                          l10n.myHomeAutoBadge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.inkPixel,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
