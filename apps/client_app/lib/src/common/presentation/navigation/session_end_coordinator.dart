import 'dart:async';

import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/settled_user.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What the app does when the session ends (BRQ-01 A18, A19, R13, AC13;
/// Story 101.5). It is not a user logout: no logout event is dispatched.
///
/// - [SessionEndReason.expired]: a "Sign in" dialog over the current
///   screen. The stale user stays in the [UserBloc] while it is open, so
///   the screen and its form stay mounted. "Sign in" stacks the sign-in
///   flow over it; signing in closes the flow onto the same screen. "Not
///   now", closing the flow without signing in, or a failing flow end in
///   guest mode.
/// - [SessionEndReason.revoked]: a "You were signed out" popup, then guest
///   mode.
///
/// Only one dialog or popup is open at a time, and a guest sees none.
class SessionEndCoordinator {
  SessionEndCoordinator({
    required this.userBloc,
    required this.signInRequest,
    required this.context,
  }) {
    signInRequest.requested.addListener(_onSignInRequestChanged);
  }

  final UserBloc userBloc;
  final SignInRequest signInRequest;

  /// The context of the root navigator, or null before it exists.
  final BuildContext? Function() context;

  bool _busy = false;
  bool _reSigningIn = false;

  void dispose() {
    signInRequest.requested.removeListener(_onSignInRequestChanged);
  }

  /// Reports that the session ended. Always resolves; the dialog result is
  /// handled here.
  Future<void> handle(SessionEndReason reason) async {
    if (_busy) return;
    final overlayContext = context();
    if (userBloc.state.user == null ||
        overlayContext == null ||
        !overlayContext.mounted) {
      // A guest or a session that is still loading has no screen to keep:
      // the user is reloaded as a guest.
      userBloc.add(const UserEvent.refreshUser());
      return;
    }

    _busy = true;
    switch (reason) {
      case SessionEndReason.revoked:
        await _showRevoked(overlayContext);
      case SessionEndReason.expired:
        await _showExpired(overlayContext);
    }
  }

  /// Called once the user signed in again. Returns whether it ended a
  /// re-sign-in: then the flow closes after the user is refreshed, onto the
  /// same screen. Otherwise the caller refreshes the user itself.
  bool completeReSignIn() {
    if (!_reSigningIn) return false;
    unawaited(_closeSignInAfterRefresh());
    return true;
  }

  Future<void> _showRevoked(BuildContext context) async {
    try {
      await KezinAlert.show<void>(
        context,
        title: context.l10n.sessionRevokedTitle,
        description: context.l10n.sessionRevokedDescription,
        dismissible: false,
        primaryAction: KezinOverlayAction<void>(
          label: context.l10n.sessionRevokedOk,
        ),
      );
    } finally {
      _busy = false;
    }
    userBloc.add(const UserEvent.refreshUser());
  }

  Future<void> _showExpired(BuildContext context) async {
    bool? signIn;
    try {
      signIn = await KezinAlert.show<bool>(
        context,
        title: context.l10n.sessionExpiredTitle,
        description: context.l10n.sessionExpiredDescription,
        primaryAction: KezinOverlayAction<bool>(
          label: context.l10n.sessionExpiredSignIn,
          value: true,
        ),
        secondaryAction: KezinOverlayAction<bool>(
          label: context.l10n.sessionExpiredNotNow,
          value: false,
        ),
      );
    } on Object {
      signIn = false;
    }

    if (signIn ?? false) {
      // The flow keeps `_busy` set until it ends.
      _reSigningIn = true;
      signInRequest.request();
      return;
    }
    _busy = false;
    userBloc.add(const UserEvent.refreshUser());
  }

  Future<void> _closeSignInAfterRefresh() async {
    await settledUser(userBloc, refresh: true);
    _reSigningIn = false;
    signInRequest.clear();
    _busy = false;
  }

  /// The flow was closed without signing in: guest mode.
  void _onSignInRequestChanged() {
    if (signInRequest.requested.value || !_reSigningIn) return;
    _reSigningIn = false;
    _busy = false;
    userBloc.add(const UserEvent.refreshUser());
  }
}
