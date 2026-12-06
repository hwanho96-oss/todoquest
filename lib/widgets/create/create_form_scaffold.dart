import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import 'form_round_icon_button.dart';

/// Shared layout for create forms: title + close row, scrollable body,
/// and a fixed bottom action area that rides above the keyboard.
class CreateFormScaffold extends StatelessWidget {
  const CreateFormScaffold({
    super.key,
    required this.title,
    this.children = const [],
    this.bottom,
  });

  final String title;

  /// Form sections, stacked vertically inside the scroll area.
  final List<Widget> children;

  /// Fixed (non-scrolling) action, typically a [FormPrimaryButton].
  final Widget? bottom;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.watch<AppState>().palette;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final bottomAction = bottom;

    return Scaffold(
      backgroundColor: palette.screenBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.maxWidth * AppSpacing.formSideFactor;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.formTitleBarTopGap),
                  SizedBox(
                    height: AppSpacing.formTitleBarHeight,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.formTitle.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FormRoundIconButton(
                          icon: Icons.close,
                          semanticLabel: l10n.a11yClose,
                          onPressed: () => _close(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formTitleBarBottomGap),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                  if (bottomAction != null)
                    Padding(
                      padding: EdgeInsets.only(
                        top: AppSpacing.formButtonTopGap,
                        bottom: bottomSafe + AppSpacing.formButtonBottomGap,
                      ),
                      child: bottomAction,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
