import 'package:flutter/material.dart';

/// Character sprite host. Animation (idle breathe) can be added here later.
class CharacterLayer extends StatelessWidget {
  const CharacterLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
