import 'package:flutter/material.dart';

/// Island sprite host. Animation (bob / float) can be added here later.
class IslandLayer extends StatelessWidget {
  const IslandLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
