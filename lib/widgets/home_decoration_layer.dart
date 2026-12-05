import 'package:flutter/material.dart';

/// Placeholder for future sky decorations (dragon, balloon, …).
///
/// Entries will be drawn between cloud layers and the island stage.
class HomeDecorationLayer extends StatelessWidget {
  const HomeDecorationLayer({super.key});

  /// Reserved decoration slots. Empty until assets are wired.
  static const List<Widget> decorations = <Widget>[];

  @override
  Widget build(BuildContext context) {
    if (decorations.isEmpty) {
      return const IgnorePointer(child: SizedBox.expand());
    }
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: decorations,
      ),
    );
  }
}
