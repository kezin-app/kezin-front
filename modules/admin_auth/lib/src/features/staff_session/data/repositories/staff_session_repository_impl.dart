import 'dart:async';

import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/data/mappers/auth_staff_identity_mapper.dart';
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_superseded_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StaffSessionRepository)
class StaffSessionRepositoryImpl implements StaffSessionRepository {
  StaffSessionRepositoryImpl(this._remoteDataSource, this._sessionStore);

  final StaffSessionRemoteDataSource _remoteDataSource;
  final StaffSessionStore _sessionStore;
  final StreamController<StaffSessionEndReason> _ended =
      StreamController<StaffSessionEndReason>.broadcast();

  Future<Either<Failure, StaffMember>>? _refreshing;

  /// Bumped whenever the session is dropped, so a refresh that was running
  /// meanwhile does not open the dropped session again.
  int _generation = 0;

  @override
  Either<Failure, String?> get accessToken => Right(_sessionStore.accessToken);

  @override
  Either<Failure, bool> isTokenOfOpenSession(String? token) =>
      Right(_sessionStore.ownsToken(token));

  @override
  Either<Failure, StaffSessionEndReason?> get lastEndReason =>
      Right(_sessionStore.endReason);

  @override
  StreamEither<StaffSessionEndReason> get sessionEnded =>
      _ended.stream.transform(
        StreamTransformer.fromHandlers(
          handleData: (reason, sink) => sink.add(Right(reason)),
          handleError: (_, _, sink) => sink.add(
            Left(UnknownFailure(source: '$runtimeType.sessionEnded')),
          ),
        ),
      );

  @override
  FutureEither<StaffMember> refresh() {
    final running = _refreshing;
    if (running != null) return running;
    final refresh = _refresh();
    _refreshing = refresh;
    return refresh.whenComplete(() => _refreshing = null);
  }

  Future<Either<Failure, StaffMember>> _refresh() async {
    final source = '$runtimeType.refresh';
    final generation = _generation;
    try {
      final session = await _remoteDataSource.refresh();
      if (generation != _generation) {
        return Left(StaffSessionSupersededFailure(source: source));
      }
      final staff = session.staff.toEntity();
      _sessionStore.open(accessToken: session.accessToken, staff: staff);
      return Right(staff);
    } on Object catch (error) {
      return Left(
        _refreshFailure(error.toAdminApiFailure(source: source)),
      );
    }
  }

  @override
  FutureEither<StaffMember> currentStaff() async {
    final source = '$runtimeType.currentStaff';
    final generation = _generation;
    try {
      final me = await _remoteDataSource.currentStaff();
      final staff = me.staff.toEntity();
      if (generation == _generation && _sessionStore.accessToken != null) {
        _sessionStore.updateStaff(staff);
      }
      return Right(staff);
    } on Object catch (error) {
      return Left(_sessionFailure(error.toAdminApiFailure(source: source)));
    }
  }

  @override
  FutureEither<Unit> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } on Object {
      // The session is dropped here either way; the server ends it on
      // idle expiry, and the next sign-in rotates the cookie.
    }
    _generation++;
    _sessionStore.clear();
    return const Right(unit);
  }

  @override
  Either<Failure, Unit> endSession(StaffSessionEndReason reason) {
    final wasOpen = _sessionStore.accessToken != null;
    _generation++;
    _sessionStore.clear(endReason: reason);
    if (wasOpen) _ended.add(reason);
    return const Right(unit);
  }

  static Failure _refreshFailure(Failure failure) {
    if (failure is AdminApiFailure &&
        failure.errorCode == 'REFRESH_TOKEN_INVALID') {
      return StaffRefreshTokenInvalidFailure(
        source: failure.source,
        details: failure.details,
      );
    }
    if (failure is AdminApiFailure &&
        failure.errorCode == 'ACCOUNT_SUSPENDED') {
      return StaffSessionEndedFailure(
        source: failure.source,
        reason: StaffSessionEndReason.revoked,
        details: failure.details,
      );
    }
    return _sessionFailure(failure);
  }

  static Failure _sessionFailure(Failure failure) {
    if (failure is! AdminApiFailure) return failure;
    final reason = switch (failure.errorCode) {
      'SESSION_IDLE_EXPIRED' => StaffSessionEndReason.idle,
      'SESSION_REVOKED' => StaffSessionEndReason.revoked,
      _ => null,
    };
    if (reason == null) return failure;
    return StaffSessionEndedFailure(
      source: failure.source,
      reason: reason,
      details: failure.details,
    );
  }
}
