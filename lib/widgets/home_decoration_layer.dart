import 'package:flutter/material.dart';

import 'dragon_flight.dart';

/// Sky decorations between far and near cloud layers (dragon, later balloon).
class HomeDecorationLayer extends StatelessWidget {
  const HomeDecorationLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DragonFlight(),
        ],
      ),
    );
  }
}
