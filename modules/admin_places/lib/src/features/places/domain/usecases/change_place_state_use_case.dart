import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/entities/place_rules.dart';
import 'package:admin_places/src/features/places/domain/analytics/place_events.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/repositories/place_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Archives a place (it disappears from the picker; events keep their
/// address) or returns an archived one to it (BRQ-13 S6 step 3; BRQ-04 A20;
/// D-13). The reason is required, 5 to 1000 characters, and is refused
/// before any request as `VALIDATION_ERROR`. Support is read-only: with that
/// role (or nobody signed in) it makes no request and fails as forbidden. The
/// server logs the change with the actor and the time (S6 step 4).
@lazySingleton
class ChangePlaceStateUseCase extends UseCase<Unit, PlaceStateChange> {
  ChangePlaceStateUseCase(this._repository, this._session);

  final PlaceRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<Unit> call(PlaceStateChange params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (reason.length < PlaceRules.reasonMinLength ||
        reason.length > PlaceRules.reasonMaxLength) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.changeState(
      PlaceStateChange(
        placeId: params.placeId,
        target: params.target,
        reason: reason,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => PlaceUseCaseEvent.failure(
            'change_state',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => PlaceUseCaseEvent.success(
            'change_state',
            properties: {'target': params.target.name},
          ),
        ),
      ),
    );
    return result;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
