import 'dart:async';

import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// How long the phone verification gate waits for the user to load.
const settledUserTimeout = Duration(seconds: 5);

/// The user of [bloc] once it is not loading (Story 101.4, D5): a signed-in
/// user is not taken for a guest while the first refresh runs, and a
/// verified phone is seen right after the flow closes.
///
/// With [refresh] a new refresh is requested first and its result awaited.
/// After [timeout] the current value is used.
Future<User?> settledUser(
  UserBloc bloc, {
  bool refresh = false,
  Duration timeout = settledUserTimeout,
}) async {
  if (!refresh) {
    final state = bloc.state;
    if (!state.status.isLoading && !state.status.isInitial) return state.user;
  }
  final settled = bloc.stream.firstWhere(
    (state) => !state.status.isLoading && !state.status.isInitial,
    // The bloc closed before it settled.
    orElse: () => bloc.state,
  );
  if (refresh) bloc.add(const UserEvent.refreshUser());
  try {
    return (await settled.timeout(timeout)).user;
  } on TimeoutException {
    return bloc.state.user;
  }
}
