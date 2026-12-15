import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

part 'detail_popup_header.dart';
part 'detail_popup_body.dart';

/// One label/value row inside [DetailPopup]'s info panel.
class DetailInfoRow {
  const DetailInfoRow({
    required this.label,
    required this.value,
    this.valueLeading,
  });

  final String label;
  final String value;
  final Widget? valueLeading;
}

/// Generic detail sheet used by shop items (and later pets). Shop-agnostic.
class DetailPopup extends StatelessWidget {
  const DetailPopup({
    super.key,
    required this.title,
    required this.onClose,
    this.onBack,
    this.backTooltip,
    this.closeTooltip,
    required this.art,
    this.numberLabel,
    this.statusLabel,
    required this.name,
    this.tags = const [],
    this.description,
    this.rows = const [],
    required this.actionLabel,
    this.actionLeading,
    required this.onAction,
    this.actionSecondary = false,
    this.message,
  });

  final String title;
  final VoidCallback onClose;
  final VoidCallback? onBack;
  final String? backTooltip;
  final String? closeTooltip;
  final Widget art;
  final String? numberLabel;
  final String? statusLabel;
  final String name;
  final List<String> tags;
  final String? description;
  final List<DetailInfoRow> rows;
  final String actionLabel;
  final Widget? actionLeading;
  final VoidCallback onAction;
  final bool actionSecondary;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxHeight =
        size.height - (AppSpacing.detailPopupScreenMarginV * 2);
    final popupWidth = size.width * AppSpacing.detailPopupWidthFactor;
    final back = onBack ?? onClose;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: popupWidth,
          maxHeight: maxHeight,
        ),
        child: Material(
          color: AppColors.popupBackground,
          borderRadius:
              BorderRadius.circular(AppSpacing.detailPopupRadius),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              left: AppSpacing.detailPopupPaddingH,
              right: AppSpacing.detailPopupPaddingH,
              top: AppSpacing.detailPopupPaddingTop,
              bottom: AppSpacing.detailPopupPaddingBottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailPopupHeader(
                  title: title,
                  onBack: back,
                  onClose: onClose,
                  backTooltip: backTooltip,
                  closeTooltip: closeTooltip,
                ),
                const SizedBox(height: AppSpacing.detailPopupArtTopGap),
                _DetailPopupArt(
                  art: art,
                  numberLabel: numberLabel,
                  statusLabel: statusLabel,
                ),
                const SizedBox(height: AppSpacing.detailPopupNameTopGap),
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.detailPopupName.copyWith(
                    color: AppColors.white,
                  ),
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.detailPopupChipTopGap),
                  _DetailPopupTags(tags: tags),
                ],
                if (description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.detailPopupBodyTopGap),
                  Text(
                    description!,
                    style: AppTextStyles.detailPopupDescription.copyWith(
                      color: AppColors.white90,
                    ),
                  ),
                ],
                if (rows.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.detailPopupInfoTopGap),
                  _DetailPopupInfo(rows: rows),
                ],
                const SizedBox(height: AppSpacing.detailPopupActionTopGap),
                if (message != null && message!.isNotEmpty) ...[
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.detailPopupMessage.copyWith(
                      color: AppColors.rewardGold,
                    ),
                  ),
                  const SizedBox(
                    height: AppSpacing.detailPopupMessageBottomGap,
                  ),
                ],
                _DetailPopupAction(
                  label: actionLabel,
                  leading: actionLeading,
                  secondary: actionSecondary,
                  onPressed: onAction,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
