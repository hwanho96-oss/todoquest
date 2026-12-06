import 'package:flutter/foundation.dart';

import '../models/goal_bundle.dart';

/// In-memory goal bundles (session only until storage lands).
mixin GoalBundleStore on ChangeNotifier {
  final List<GoalBundle> _bundles = [];

  List<GoalBundle> get bundles => List.unmodifiable(_bundles);

  void addBundle(GoalBundle bundle) {
    _bundles.add(bundle);
    notifyListeners();
  }
}
