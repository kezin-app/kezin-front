import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/analytics/place_events.dart';
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_draft_validator.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_form_invalid_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class SavePlaceParams extends Equatable {
  const SavePlaceParams({required this.draft, this.revision});

  /// The version of the place to change; null adds a new one.
  final PlaceRevision? revision;
  final PlaceDraft draft;

  @override
  List<Object?> get props => [revision, draft];
}

/// Adds a place to the catalog or replaces the curated fields of one (BRQ-13
/// S6 steps 1-2, 4; D-13). It refuses the form before any request when the
/// contract's rules are broken (`PlaceFormInvalidFailure`). Support is
/// read-only: with that role (or nobody signed in) it makes no request and
/// fails as forbidden. The server moves the confirmation date to today when
/// the hours, the exceptions or the access rules change, notifies the
/// Organizers of upcoming events outside the new hours, and logs the change
/// with the actor and the time.
@lazySingleton
class SavePlaceUseCase extends UseCase<PlaceDetails, SavePlaceParams> {
  SavePlaceUseCase(this._repository, this._session, this._changes);

  final PlaceFormRepository _repository;
  final AdminStaffSessionContract _session;
  final PlaceCatalogChanges _changes;

  @override
  FutureEither<PlaceDetails> call(SavePlaceParams params) async {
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
    final issues = PlaceDraftValidator.validate(params.draft);
    if (issues.isNotEmpty) {
      return Left(PlaceFormInvalidFailure(source: source, issues: issues));
    }
    final revision = params.revision;
    final result = revision == null
        ? await _repository.create(params.draft)
        : await _repository.update(revision, params.draft);
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => PlaceUseCaseEvent.failure(
            'save',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => PlaceUseCaseEvent.success(
            'save',
            properties: {'new': revision == null},
          ),
        ),
      ),
    );
    if (result.isRight()) _changes.announce();
    return result;
  }
}
