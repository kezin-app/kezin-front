import 'dart:async';

import 'package:flutter/widgets.dart';

/// The browser address of the router, with two more rules: after
/// [replaceNextEntry] the next address the browser gets takes over the
/// current history entry instead of adding one; and an address the browser
/// reports (Back, Forward, typed) may be held until [beforeLeaving] agrees,
/// else the browser gets the address of the screen back (BRQ-13 R16).
///
/// The router's own `markUrlStateForReplace` cannot do the first: the flag
/// goes to the next state the router builds, which during a change of the
/// root screens is often one that is never reported.
class AdminRouteInformationProvider extends RouteInformationProvider
    with ChangeNotifier {
  AdminRouteInformationProvider(
    this._inner, {
    required this.isTransient,
    this.beforeLeaving,
  }) : _value = _inner.value;

  final RouteInformationProvider _inner;

  /// Whether an address is not a page of its own and is not reported.
  final bool Function(String? location) isTransient;

  /// Null when going from one address to the other loses no input; else the
  /// question, which completes with whether to go on.
  final Future<bool>? Function(Uri from, Uri to)? beforeLeaving;

  /// The address the router has been given, or has reported.
  RouteInformation _value;
  bool _replaces = false;
  bool _listening = false;

  void replaceNextEntry() => _replaces = true;

  @override
  RouteInformation get value => _value;

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    if (isTransient(routeInformation.uri.toString())) return;
    _inner.routerReportsNewRouteInformation(
      routeInformation,
      type: _replaces ? RouteInformationReportingType.neglect : type,
    );
    _value = routeInformation;
    _replaces = false;
  }

  void _onBrowserAddress() {
    final next = _inner.value;
    final question = beforeLeaving?.call(_value.uri, next.uri);
    if (question == null) return _give(next);
    unawaited(
      question.then((go) {
        if (go) return _give(next);
        // The browser already shows the other address: put ours back.
        _inner.routerReportsNewRouteInformation(
          _value,
          type: RouteInformationReportingType.navigate,
        );
      }),
    );
  }

  void _give(RouteInformation next) {
    _value = next;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_listening) return;
    _listening = true;
    _inner.addListener(_onBrowserAddress);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners || !_listening) return;
    _listening = false;
    _inner.removeListener(_onBrowserAddress);
  }
}
