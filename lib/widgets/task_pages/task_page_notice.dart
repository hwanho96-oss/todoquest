import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../notice_card.dart';

/// Single [NoticeCard] in a scrollable page (empty / all-done states).
class TaskPageNotice extends StatelessWidget {
  const TaskPageNotice({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ListView(
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: size.width * AppSpacing.cardWidthFactor,
            height: size.height * AppSpacing.cardHeightFactor,
            child: NoticeCard(title: title),
          ),
        ),
      ],
    );
  }
}
