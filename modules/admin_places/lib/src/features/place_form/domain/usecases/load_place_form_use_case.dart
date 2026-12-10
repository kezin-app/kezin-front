import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/analytics/place_events.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_data.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class LoadPlaceFormParams {
  const LoadPlaceFormParams({this.placeId});

  /// The place to edit; null opens an empty form for a new one.
  final String? placeId;
}

/// Opens the place form (BRQ-13 S6 step 1): reads the choices the form offers
/// (cities, districts, event categories) and, when a place is edited, the
/// place itself, and works out what the signed-in role may do: Support reads
/// only (BRQ-13 4.2). A new place is refused for Support without a request.
/// The server stays the authority: a `403` comes back as a failure.
@lazySingleton
class LoadPlaceFormUseCase extends UseCase<PlaceFormData, LoadPlaceFormParams> {
  LoadPlaceFormUseCase(this._repository, this._session);

  final PlaceFormRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<PlaceFormData> call(LoadPlaceFormParams params) async {
    final staff = _session.currentStaff;
    final canEdit = staff != null && staff.role != AdminStaffRole.support;
    final placeId = params.placeId;
    // Support does not add places: a new place is refused without a request.
    if (placeId == null && !canEdit) {
      return Left(
        AdminApiFailure(
          source: '$runtimeType.call',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: const FailureDetails(statusCode: 403),
        ),
      );
    }
    final catalogResult = await _repository.catalog();
    final placeResult = placeId == null ? null : await _repository.get(placeId);
    final failure =
        catalogResult.fold<Failure?>((f) => f, (_) => null) ??
        placeResult?.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) return _failed(failure);
    final catalog = catalogResult.getOrElse(() => PlaceCatalog.empty);
    final place = placeResult?.fold<PlaceDetails?>((_) => null, (p) => p);
    unawaited(
      Analytics.track(
        PlaceUseCaseEvent.success(
          'load_form',
          properties: {'edit': placeId != null, 'can_edit': canEdit},
        ),
      ),
    );
    return Right(
      PlaceFormData(catalog: catalog, place: place, canEdit: canEdit),
    );
  }

  Either<Failure, PlaceFormData> _failed(Failure failure) {
    unawaited(
      Analytics.track(
        PlaceUseCaseEvent.failure(
          'load_form',
          properties: {
            AnalyticsPropertyKeys.failureType: failure.details?.type.name,
            AnalyticsPropertyKeys.failureSource: failure.source,
          },
        ),
      ),
    );
    return Left(failure);
  }
}
