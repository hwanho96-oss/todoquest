part of 'detail_popup.dart';

class _DetailPopupHeader extends StatelessWidget {
  const _DetailPopupHeader({
    required this.title,
    required this.onBack,
    required this.onClose,
    this.backTooltip,
    this.closeTooltip,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final String? backTooltip;
  final String? closeTooltip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _DetailPopupRoundButton(
          icon: Icons.chevron_left,
          onTap: onBack,
          tooltip: backTooltip,
        ),
        const SizedBox(width: AppSpacing.detailPopupHeaderTitleGap),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.detailPopupTitle.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
        _DetailPopupRoundButton(
          icon: Icons.close,
          onTap: onClose,
          tooltip: closeTooltip,
        ),
      ],
    );
  }
}

class _DetailPopupRoundButton extends StatelessWidget {
  const _DetailPopupRoundButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppColors.popupFill,
      shape: const CircleBorder(
        side: BorderSide(
          color: AppColors.white25,
          width: AppSpacing.detailPopupHeaderButtonBorderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSpacing.detailPopupHeaderButtonSize,
          height: AppSpacing.detailPopupHeaderButtonSize,
          child: Icon(icon, color: AppColors.white, size: 20),
        ),
      ),
    );
    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _DetailPopupAction extends StatelessWidget {
  const _DetailPopupAction({
    required this.label,
    required this.leading,
    required this.secondary,
    required this.onPressed,
  });

  final String label;
  final Widget? leading;
  final bool secondary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth * AppSpacing.detailPopupActionWidthFactor;
        return Center(
          child: SizedBox(
            width: width,
            height: AppSpacing.detailPopupActionHeight,
            child: Material(
              color:
                  secondary ? AppColors.popupFill : AppColors.rewardGold,
              borderRadius: BorderRadius.circular(
                AppSpacing.detailPopupActionRadius,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: DecoratedBox(
                  decoration: secondary
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.detailPopupActionRadius,
                          ),
                          border: Border.all(color: AppColors.white25),
                        )
                      : const BoxDecoration(),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(
                            width: AppSpacing.detailPopupActionIconGap,
                          ),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.detailPopupAction.copyWith(
                              color: secondary
                                  ? AppColors.white
                                  : AppColors.textOnGold,
                            ),
                          ),
                        ),
                      ],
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
