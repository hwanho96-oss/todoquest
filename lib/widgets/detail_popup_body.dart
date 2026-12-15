part of 'detail_popup.dart';

class _DetailPopupArt extends StatelessWidget {
  const _DetailPopupArt({
    required this.art,
    this.numberLabel,
    this.statusLabel,
  });

  final Widget art;
  final String? numberLabel;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    final hasNumber = numberLabel != null && numberLabel!.isNotEmpty;
    final hasStatus = statusLabel != null && statusLabel!.isNotEmpty;

    return SizedBox(
      height: AppSpacing.detailPopupArtHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(AppSpacing.detailPopupArtRadius),
          border: Border.all(
            color: AppColors.white40,
            width: AppSpacing.detailPopupArtBorderWidth,
          ),
        ),
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(AppSpacing.detailPopupArtRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              art,
              if (hasNumber)
                Positioned(
                  left: AppSpacing.detailPopupBadgeInset,
                  top: AppSpacing.detailPopupBadgeInset,
                  child: _DetailPopupBadge(
                    label: numberLabel!,
                    style: AppTextStyles.detailPopupNumber.copyWith(
                      color: AppColors.white90,
                    ),
                  ),
                ),
              if (hasStatus)
                Positioned(
                  right: AppSpacing.detailPopupBadgeInset,
                  top: AppSpacing.detailPopupBadgeInset,
                  child: _DetailPopupBadge(
                    label: statusLabel!,
                    style: AppTextStyles.detailPopupStatus.copyWith(
                      color: AppColors.rewardGold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPopupBadge extends StatelessWidget {
  const _DetailPopupBadge({required this.label, required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.popupFill,
        borderRadius:
            BorderRadius.circular(AppSpacing.detailPopupBadgeRadius),
        border: Border.all(
          color: AppColors.white25,
          width: AppSpacing.detailPopupBadgeBorderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.detailPopupBadgePaddingH,
        ),
        child: SizedBox(
          height: AppSpacing.detailPopupBadgeHeight,
          child: Center(
            child: Text(label, style: style, maxLines: 1),
          ),
        ),
      ),
    );
  }
}

class _DetailPopupTags extends StatelessWidget {
  const _DetailPopupTags({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.detailPopupChipGap,
      runSpacing: AppSpacing.detailPopupChipGap,
      children: [
        for (var i = 0; i < tags.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              color: i == 0 ? AppColors.rewardGold : AppColors.popupFill,
              borderRadius:
                  BorderRadius.circular(AppSpacing.detailPopupChipRadius),
              border: i == 0 ? null : Border.all(color: AppColors.white25),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.detailPopupChipPaddingH,
              ),
              child: SizedBox(
                height: AppSpacing.detailPopupChipHeight,
                child: Center(
                  child: Text(
                    tags[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: i == 0
                        ? AppTextStyles.detailPopupChipPrimary.copyWith(
                            color: AppColors.textOnGold,
                          )
                        : AppTextStyles.detailPopupChip.copyWith(
                            color: AppColors.white,
                          ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DetailPopupInfo extends StatelessWidget {
  const _DetailPopupInfo({required this.rows});

  final List<DetailInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.popupPanelFill,
        borderRadius:
            BorderRadius.circular(AppSpacing.detailPopupInfoRadius),
        border: Border.all(
          color: AppColors.white25,
          width: AppSpacing.detailPopupInfoBorderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.detailPopupInfoPaddingH,
          vertical: AppSpacing.detailPopupInfoPaddingV,
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const SizedBox(height: AppSpacing.detailPopupInfoRowGap),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rows[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.detailPopupInfoLabel.copyWith(
                        color: AppColors.white70,
                      ),
                    ),
                  ),
                  if (rows[i].valueLeading != null) ...[
                    rows[i].valueLeading!,
                    const SizedBox(
                      width: AppSpacing.detailPopupInfoIconGap,
                    ),
                  ],
                  Flexible(
                    child: Text(
                      rows[i].value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.detailPopupInfoValue.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
