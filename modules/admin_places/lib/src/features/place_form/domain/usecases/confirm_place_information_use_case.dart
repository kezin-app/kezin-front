import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/analytics/place_events.dart';
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// "Information is still correct": moves the confirmation date of a place to
/// today without any other change (`confirm_checked`; BRQ-13 S6 step 2; D-13).
/// It reads the place as the server holds it and saves it again unchanged
/// with the confirmation, so nothing typed in the form is saved with it. The
/// revision is the one the form holds: a place changed by someone else since
/// then is refused (`PLACE_CHANGED`), so the form never adopts a version the
/// staff member has not seen.
/// Support is read-only: with that role (or nobody signed in) it makes no
/// request and fails as forbidden.
@lazySingleton
class ConfirmPlaceInformationUseCase
    extends UseCase<PlaceDetails, PlaceRevision> {
  ConfirmPlaceInformationUseCase(
    this._repository,
    this._session,
    this._changes,
  );

  final PlaceFormRepository _repository;
  final AdminStaffSessionContract _session;
  final PlaceCatalogChanges _changes;

  @override
  FutureEither<PlaceDetails> call(PlaceRevision params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: const FailureDetails(statusCode: 403),
        ),
      );
    }
    final current = await _repository.get(params.placeId);
    final result = await current.fold(
      (failure) => Future.value(Left<Failure, PlaceDetails>(failure)),
      (place) => _repository.update(
        params,
        place.draft.copyWith(confirmChecked: true),
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => PlaceUseCaseEvent.failure(
            'confirm',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => PlaceUseCaseEvent.success('confirm'),
        ),
      ),
    );
    if (result.isRight()) _changes.announce();
    return result;
  }
}
