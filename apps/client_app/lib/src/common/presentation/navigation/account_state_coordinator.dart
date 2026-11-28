import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// What the app does when the API layer reports the state of the account
/// (BRQ-01 A19, FR-010, Story 101.6).
///
/// - A restriction (the `account_restriction` of a refresh, or a refused
///   operation of a restricted session) is kept in the
///   [AccountRestrictionHolder] and the user is refreshed, so the root
///   resolver switches to the restricted state. No token is cleared.
/// - A pending deletion (the session was ended by the refresh) opens the
///   deletion state over the guest Feed and reloads the user as a guest.
class AccountStateCoordinator {
  AccountStateCoordinator({
    required this.userBloc,
    required this.restrictionHolder,
    required this.deletionRequest,
    required this.signInRequest,
    required this.registrationRequest,
  });

  final UserBloc userBloc;
  final AccountRestrictionHolder restrictionHolder;
  final AccountDeletionRequest deletionRequest;
  final SignInRequest signInRequest;
  final RegistrationRequest registrationRequest;

  ApiClientFactory? _factory;
  Future<void> Function(AccountStateReport)? _handler;

  /// Reports of [factory] go to [handle].
  void bind(ApiClientFactory factory) {
    _factory = factory;
    Future<void> handler(AccountStateReport report) async => handle(report);
    _handler = handler;
    factory.registerAccountStateHandler(handler);
  }

  void dispose() {
    final handler = _handler;
    if (handler != null) _factory?.unregisterAccountStateHandler(handler);
  }

  void handle(AccountStateReport report) {
    switch (report) {
      case AccountRestrictionReport():
        _onRestriction(report);
      case AccountDeletionPendingReport(:final dueOn):
        // The session ended: a guest sees the state over the Feed.
        signInRequest.clear();
        registrationRequest.clear();
        restrictionHolder.clear();
        deletionRequest.request(dueOn: dueOn);
        _refresh();
    }
  }

  void _onRestriction(AccountRestrictionReport report) {
    final restriction = AccountRestriction(
      status: report.banned ? UserStatus.banned : UserStatus.suspended,
      reason: report.statusReason,
      blockedUntil: report.blockedUntil,
      appealCaseId: report.appealCaseId,
    );
    restrictionHolder.hold(restriction);

    final state = userBloc.state;
    final user = state.user;
    if (user?.restriction == restriction) return;
    // A refused operation always switches the state. A restricted refresh
    // does when a user is shown and no load is running (a running load
    // already reads the restricted status).
    if (report.blockedOperation || (user != null && !state.status.isLoading)) {
      _refresh();
    }
  }

  bool _refreshing = false;

  /// One refresh at a time: parallel reports share it.
  void _refresh() {
    if (_refreshing) return;
    _refreshing = true;
    userBloc.add(const UserEvent.refreshUser());
    unawaited(
      userBloc.stream
          .firstWhere((state) => !state.status.isLoading)
          .timeout(const Duration(seconds: 15))
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(() => _refreshing = false),
    );
  }
}
