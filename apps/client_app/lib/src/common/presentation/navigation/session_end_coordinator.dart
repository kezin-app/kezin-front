import 'dart:async';

import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/settled_user.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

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
/// Only one dialog or popup is open at a time, and a guest sees none. After
/// the first report no further one is shown while the stale user is still
/// there; it is forgotten once the user bloc emits a guest or another user.
class SessionEndCoordinator {
  SessionEndCoordinator({
    required this.userBloc,
    required this.signInRequest,
    required this.context,
    this.restrictionHolder,
    this.onOtherAccountSignedIn,
    this.onGuestMode,
  }) {
    signInRequest.requested.addListener(_onSignInRequestChanged);
    _userSubscription = userBloc.stream.listen(_onUserState);
  }

  final UserBloc userBloc;
  final SignInRequest signInRequest;

  /// Forgotten when the session ends, so a later sign-in starts clean.
  final AccountRestrictionHolder? restrictionHolder;

  /// Called when another account than the one that expired signs in again:
  /// what the previous account was about to do is forgotten (Story 101.7,
  /// D6).
  final VoidCallback? onOtherAccountSignedIn;

  /// Called when the session ended for good and the user is a guest again:
  /// the pages above the shell (a form of the signed-out user) close, so the
  /// guest lands on the shell (spec 101-5: "guest mode, Feed").
  final VoidCallback? onGuestMode;

  /// The context of the root navigator, or null before it exists.
  final BuildContext? Function() context;

  StreamSubscription<UserState>? _userSubscription;
  ApiClientFactory? _factory;
  Future<void> Function(SessionEndReason)? _factoryHandler;

  bool _busy = false;
  bool _ended = false;
  bool _reSigningIn = false;
  bool _closing = false;
  String? _staleUserId;

  /// Reports of the factory's session endings go to [handle]. They are not
  /// awaited: the interceptor waits for its handler, and the dialog waits
  /// for the user.
  void bind(ApiClientFactory factory) {
    _factory = factory;
    Future<void> handler(SessionEndReason reason) async =>
        unawaited(handle(reason));
    _factoryHandler = handler;
    factory.registerSessionEndHandler(handler);
  }

  void dispose() {
    final handler = _factoryHandler;
    if (handler != null) _factory?.unregisterSessionEndHandler(handler);
    signInRequest.requested.removeListener(_onSignInRequestChanged);
    unawaited(_userSubscription?.cancel());
  }

  /// The user signed in (any flow). After an expired session the flow
  /// closes once the user is refreshed; otherwise the user is refreshed.
  void onAuthenticated() {
    if (!completeReSignIn()) userBloc.add(const UserEvent.refreshUser());
  }

  /// Reports that the session ended. Always resolves; the dialog result is
  /// handled here.
  Future<void> handle(SessionEndReason reason) async {
    restrictionHolder?.clear();
    if (_busy || _ended) return;
    final overlayContext = context();
    final user = userBloc.state.user;
    if (user == null || overlayContext == null || !overlayContext.mounted) {
      // A guest or a session that is still loading has no screen to keep:
      // the user is reloaded as a guest.
      userBloc.add(const UserEvent.refreshUser());
      return;
    }

    _busy = true;
    _ended = true;
    _staleUserId = user.id;
    switch (reason) {
      case SessionEndReason.revoked:
        await _showRevoked(overlayContext);
      case SessionEndReason.expired:
        await _showExpired(overlayContext);
    }
  }

  /// Called once the user signed in again. Returns whether it ended a
  /// re-sign-in: then the flow closes after the user is refreshed, onto the
  /// same screen (or the Feed for another account). Otherwise the caller
  /// refreshes the user itself. A second call while closing does nothing.
  bool completeReSignIn() {
    if (!_reSigningIn) return false;
    if (_closing) return true;
    _closing = true;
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
    } on Object {
      // The popup could not be shown: the user is signed out anyway.
    } finally {
      _busy = false;
      _enterGuestMode();
    }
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
    _enterGuestMode();
  }

  Future<void> _closeSignInAfterRefresh() async {
    User? fresh;
    try {
      fresh = await settledUser(userBloc, refresh: true);
    } on Object {
      userBloc.add(const UserEvent.refreshUser());
    } finally {
      _reSigningIn = false;
      _closing = false;
      _busy = false;
      _ended = false;
      signInRequest.clear();
      // Another account must not land on the previous user's screens and
      // forms: the whole stack is rebuilt on the Feed.
      if (fresh != null && fresh.id != _staleUserId) {
        onOtherAccountSignedIn?.call();
        signInRequest.resetForNewAccount();
      }
    }
  }

  /// The flow was closed without signing in: guest mode.
  void _onSignInRequestChanged() {
    if (signInRequest.requested.value || !_reSigningIn || _closing) return;
    _reSigningIn = false;
    _busy = false;
    _enterGuestMode();
  }

  void _enterGuestMode() {
    userBloc.add(const UserEvent.refreshUser());
    onGuestMode?.call();
  }

  void _onUserState(UserState state) {
    if (!_ended || _busy) return;
    final user = state.user;
    if (user == null || user.id != _staleUserId) _ended = false;
  }
}
