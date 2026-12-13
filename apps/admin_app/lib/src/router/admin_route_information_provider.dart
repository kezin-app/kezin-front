import 'package:flutter/widgets.dart';

/// The browser address of the router, with one more rule: after
/// [replaceNextEntry] the next address the browser gets takes over the
/// current history entry instead of adding one.
///
/// The router's own `markUrlStateForReplace` cannot do this: the flag goes to
/// the next state the router builds, which during a change of the root
/// screens is often one that is never reported.
class AdminRouteInformationProvider extends RouteInformationProvider {
  AdminRouteInformationProvider(this._inner, {required this.isTransient});

  final RouteInformationProvider _inner;

  /// Whether an address is not a page of its own and is not reported.
  final bool Function(String? location) isTransient;

  bool _replaces = false;

  void replaceNextEntry() => _replaces = true;

  @override
  RouteInformation get value => _inner.value;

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
    _replaces = false;
  }

  @override
  void addListener(VoidCallback listener) => _inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _inner.removeListener(listener);
}
