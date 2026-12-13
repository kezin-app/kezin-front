import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Where Back returns to from a screen that was opened from another section.
///
/// Every section keeps its own stack, so a profile opened from a case lies on
/// the users list, not on the case. The router records such an opening here,
/// and when Back closes that screen the section it was opened from comes back.
class AdminScreenOrigins {
  /// By section (the route name of its host) and the position of the opened
  /// screen in that section's stack.
  final Map<(String, int), String> _origins = {};

  /// Called to show the section (by the route name of its host) again.
  ValueChanged<String>? onReturn;

  /// The screen at [depth] of the stack of [section] was opened from the
  /// section [origin].
  void record({
    required String section,
    required int depth,
    required String origin,
  }) => _origins[(section, depth)] = origin;

  /// Drops what is known about [section], or about every section.
  void forget([String? section]) =>
      _origins.removeWhere((key, _) => section == null || key.$1 == section);

  /// An observer for one navigator; a navigator cannot share it.
  NavigatorObserver toObserver() => _OriginObserver(this);

  void _removed(StackRouter stack) {
    final section = stack.routeData.name;
    // The pages left are those under the closed one.
    final depth = stack.stack.length;
    // A removal while the frame is built comes from the pages of the router
    // (browser history, a replaced step), not from Back.
    final back =
        SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks;
    if (back) {
      final origin = _origins.remove((section, depth));
      if (origin != null) scheduleMicrotask(() => onReturn?.call(origin));
      return;
    }
    // A replaced screen is back at its position by now; a gone one is not.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final length = stack.stack.length;
      _origins.removeWhere(
        (key, _) => key.$1 == section && key.$2 >= length,
      );
    });
  }
}

class _OriginObserver extends NavigatorObserver {
  _OriginObserver(this._origins);

  final AdminScreenOrigins _origins;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _closed(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _closed(route);

  void _closed(Route<dynamic> route) {
    final page = route.settings;
    if (page is! AutoRoutePage) return;
    final router = page.routeData.router;
    if (router is StackRouter) _origins._removed(router);
  }
}
