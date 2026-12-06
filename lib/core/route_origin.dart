import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Location of the tab route that sits under the currently pushed screens.
const String _homeLocation = '/home';
const String _createLocationPrefix = '/create';

/// True when the screen below the current pushed route is the home tab.
///
/// Walks the router's match list for the first non-create leaf (the tab the
/// create form was opened from).
bool isPreviousRouteHome(BuildContext context) {
  final matches = GoRouter.of(
    context,
  ).routerDelegate.currentConfiguration.matches;
  for (final leaf in _leaves(matches)) {
    if (leaf.startsWith(_createLocationPrefix)) continue;
    return leaf == _homeLocation;
  }
  return false;
}

Iterable<String> _leaves(List<RouteMatchBase> matches) sync* {
  for (final match in matches) {
    if (match is ShellRouteMatch) {
      yield* _leaves(match.matches);
    } else {
      yield match.matchedLocation;
    }
  }
}
