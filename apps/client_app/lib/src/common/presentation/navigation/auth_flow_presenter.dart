import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_auth/client_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Shows the sign-in flow or the registration above a page pushed over the
/// root (BRQ-01 S2, S11, AC20; Story 101.7).
///
/// The flows are children of the declarative root stack, so a page pushed
/// over the root (the event page, a wall, the private invitation, the event
/// form) hides them: a guest who taps Join there would see nothing happen.
/// While such a page is the top of the root router, a request is presented
/// as a route of the root router instead, on top of it: the page stays
/// underneath, Back returns to it, and a completed sign-in closes the flow
/// onto it. With no page over the root, the declarative stack shows the flow
/// as before (the tab walls, the launch).
class AuthFlowPresenter {
  AuthFlowPresenter({
    required this.router,
    required SignInRequest signInRequest,
    required RegistrationRequest registrationRequest,
  }) {
    _flows = [
      _AboveFlow(
        router: router,
        routeName: AuthWrapperRoute.name,
        route: const AuthWrapperRoute(),
        requested: signInRequest.requested,
        presentAbove: signInRequest.presentAbove,
        clearRequest: signInRequest.clear,
      ),
      _AboveFlow(
        router: router,
        routeName: RegistrationRoute.name,
        route: const RegistrationRoute(),
        requested: registrationRequest.requested,
        presentAbove: registrationRequest.presentAbove,
        clearRequest: registrationRequest.clear,
      ),
    ];
  }

  final StackRouter router;
  late final List<_AboveFlow> _flows;

  /// Completes when no flow is leaving the root stack any more. A modal
  /// opened over the root navigator while a page below it is still being
  /// removed is removed with that page, so what follows a completed sign-in
  /// (the prompt of a pending action) waits for this.
  Future<void> closed() async {
    while (_flows.any((flow) => flow.leaving)) {
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void dispose() {
    for (final flow in _flows) {
      flow.dispose();
    }
  }
}

class _AboveFlow {
  _AboveFlow({
    required this.router,
    required this.routeName,
    required this.route,
    required this.requested,
    required this.presentAbove,
    required this.clearRequest,
  }) {
    requested.addListener(_sync);
  }

  final StackRouter router;
  final String routeName;
  final PageRouteInfo<dynamic> route;
  final ValueListenable<bool> requested;
  final void Function({required bool above}) presentAbove;
  final VoidCallback clearRequest;

  bool _above = false;
  int _generation = 0;

  /// Frames left until the flow that was just removed is out of the
  /// navigator.
  int _framesToLeave = 0;

  bool get leaving => _framesToLeave > 0;

  void dispose() => requested.removeListener(_sync);

  /// A page other than the root is on top of the root router.
  bool get _coveredByPage {
    final stack = router.stack;
    return stack.isNotEmpty &&
        stack.last.routeData.name != RootNavigationRoute.name;
  }

  void _sync() {
    if (requested.value && !_above && _coveredByPage) {
      _present();
    } else if (!requested.value && _above) {
      _close();
    }
  }

  void _present() {
    _above = true;
    final generation = ++_generation;
    presentAbove(above: true);
    unawaited(
      router.push<void>(route).whenComplete(() {
        // The user left the flow (Back): the request ends with it. A flow
        // closed by the request itself already moved on.
        if (!_above || generation != _generation) return;
        _above = false;
        presentAbove(above: false);
        clearRequest();
      }),
    );
  }

  void _close() {
    _above = false;
    _generation++;
    presentAbove(above: false);
    router.removeWhere((page) => page.name == routeName);
    _leaveInFrames(2);
  }

  /// The removal is applied by the navigator in the next frame, and the
  /// route is gone one frame after (it has no exit animation).
  void _leaveInFrames(int frames) {
    _framesToLeave = frames;
    void tick(Duration _) {
      _framesToLeave--;
      if (_framesToLeave > 0) {
        WidgetsBinding.instance.addPostFrameCallback(tick);
      }
    }

    WidgetsBinding.instance
      ..addPostFrameCallback(tick)
      ..scheduleFrame();
  }
}
