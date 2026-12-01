import 'dart:async';

import 'package:admin_places/src/features/places/domain/analytics/place_events.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/repositories/place_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the catalog places with the confirmation date and the 90-day flag
/// (BRQ-13 S6 steps 1-2) and works out what the signed-in role may do:
/// Support reads only (BRQ-13 4.2). The server stays the authority: a `403`
/// comes back as a failure.
@lazySingleton
class ListPlacesUseCase extends UseCase<PlacePage, PlaceListQuery> {
  ListPlacesUseCase(this._repository, this._session);

  final PlaceRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<PlacePage> call(PlaceListQuery params) async {
    final result = await _repository.list(
      params.copyWith(page: params.page < 1 ? 1 : params.page),
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            PlaceUseCaseEvent.failure(
              'list',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (page) {
        final staff = _session.currentStaff;
        final canManage = staff != null && staff.role != AdminStaffRole.support;
        unawaited(
          Analytics.track(
            PlaceUseCaseEvent.success(
              'list',
              properties: {'items': page.items.length, 'can_manage': canManage},
            ),
          ),
        );
        return Right(page.withCanManage(canManage: canManage));
      },
    );
  }
}
