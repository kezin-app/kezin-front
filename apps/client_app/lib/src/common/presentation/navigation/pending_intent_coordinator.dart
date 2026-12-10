import 'dart:async';

import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/navigation/pending_tab_selection.dart';
import 'package:client_app/src/common/presentation/navigation/settled_user.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Resumes what a guest was about to do once sign-in or registration has
/// completed and the user is loaded (BRQ-01 S2, S11, R4, A5, A26, AC4;
/// Story 101.7, D4, D6).
///
/// - A tab is selected in the shell; a profile is opened through the
///   the path opener when one is provided (otherwise the shell
///   stays).
/// - An action with a registered handler is offered behind a prompt and
///   runs only on Confirm; Cancel or dismissing drops it. A handler that
///   throws shows an error Snackbar. The intent is removed when taken, so
///   nothing runs twice.
/// - Whether the user may resume anything is decided by
///   [ResolvePendingIntentUseCase]; this class only runs the UI effects.
/// - A second call while one is running returns at once, so the prompt is
///   never shown twice.
class PendingIntentCoordinator {
  PendingIntentCoordinator({
    required this.userBloc,
    required this.resolveUseCase,
    required this.clearUseCase,
    required this.handlers,
    required this.openPath,
    required this.tabSelection,
    required this.context,
    this.onError,
    this.flowClosed,
  });

  /// Completes once a sign-in flow that is leaving the root stack is gone
  /// (`AuthFlowPresenter.closed`). A prompt opened while it still leaves
  /// would leave with it.
  final Future<void> Function()? flowClosed;

  /// Told about errors that are swallowed (a throwing route opener).
  final void Function(Object error, StackTrace stackTrace)? onError;

  bool _running = false;

  final UserBloc userBloc;
  final PendingActionRegistry handlers;
  final void Function(String path) openPath;
  final PendingTabSelection tabSelection;

  /// The context of the root navigator, or null before it exists.
  final BuildContext? Function() context;

  final ResolvePendingIntentUseCase resolveUseCase;
  final ClearPendingIntentUseCase clearUseCase;

  /// The user signed in or registered: waits for the loaded user and
  /// resumes the pending intent, if any.
  Future<void> onAuthenticated() async {
    if (_running) return;
    _running = true;
    try {
      await _resume();
    } finally {
      _running = false;
    }
  }

  Future<void> _resume() async {
    final User? user;
    try {
      user = await settledUser(userBloc, refresh: true);
    } on Object {
      return;
    }
    // The user did not load: the intent stays for the next sign-in.
    if (user == null) return;

    final result = await resolveUseCase(
      ResolvePendingIntentParams(user: user, handlers: handlers),
    );
    final resolution = result.fold((_) => null, (resolution) => resolution);
    switch (resolution) {
      case null || NoPendingResolution():
        // Nothing to resume: no stale tab request stays behind.
        tabSelection.take();
      case OpenPendingDestination(:final destination):
        _open(destination);
      case ConfirmPendingAction(:final action):
        await _offer(action);
    }
  }

  /// Forgets the pending intent (sign-out, another account signing in).
  Future<void> clear() async {
    tabSelection.take();
    await clearUseCase(const NoParams());
  }

  void _open(PendingDestination destination) {
    switch (destination) {
      case PendingRequestDestination(:final requestId):
        _openPath(ClientProfilePaths.requestDetailOf(requestId));
      case PendingTabDestination(:final tab):
        tabSelection.request(tab);
      case PendingProfileDestination(:final userId):
        _openPath(ClientProfilePaths.publicProfileOf(userId));
    }
  }

  /// Without an opener the shell stays where it is; a failing opener is
  /// reported and the shell stays too.
  void _openPath(String path) {
    try {
      openPath(path);
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);
    }
  }

  Future<void> _offer(PendingAction action) async {
    await flowClosed?.call();
    final handler = handlers.handlerFor(action.type);
    final overlayContext = context();
    if (handler == null || overlayContext == null || !overlayContext.mounted) {
      return;
    }
    final l10n = overlayContext.l10n;
    bool? confirmed;
    try {
      confirmed = await KezinAlert.show<bool>(
        overlayContext,
        title: l10n.pendingActionTitle(handler.label(overlayContext)),
        primaryAction: KezinOverlayAction<bool>(
          label: l10n.pendingActionConfirm,
          value: true,
        ),
        secondaryAction: KezinOverlayAction<bool>(
          label: l10n.pendingActionCancel,
          value: false,
        ),
      );
    } on Object {
      return;
    }
    if (confirmed != true) return;

    final runContext = context();
    if (runContext == null || !runContext.mounted) return;
    try {
      await handler.run(runContext, action);
    } on Object {
      final errorContext = context();
      if (errorContext != null && errorContext.mounted) {
        KezinSnackbar.show(
          errorContext,
          message: errorContext.l10n.pendingActionFailed,
        );
      }
    }
  }
}
