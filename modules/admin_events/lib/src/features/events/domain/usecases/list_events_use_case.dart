import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/analytics/event_events.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListEventsParams extends Equatable {
  const ListEventsParams({this.page = 1, this.filter = EventFilter.none});

  final int page;
  final EventFilter filter;

  @override
  List<Object?> get props => [page, filter];
}

/// Finds events for staff by id, title, Organizer, state, kind, the
/// post-review flag and a start range (BRQ-13 S3 steps 1-2, R3, A1). All
/// four roles may look events up; the server stays the authority (a `403`
/// comes back as a failure). A search text over 80 characters, an
/// Organizer that is not an id and a range that ends before it starts are
/// refused before any request as `VALIDATION_ERROR`.
@lazySingleton
class ListEventsUseCase extends UseCase<EventSummaryPage, ListEventsParams> {
  ListEventsUseCase(this._repository);

  static final _uuid = RegExp(
    '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{12}$',
  );

  final EventRepository _repository;

  @override
  FutureEither<EventSummaryPage> call(ListEventsParams params) async {
    final source = '$runtimeType.call';
    final filter = params.filter.copyWith(
      query: params.filter.query.trim(),
      organizerId: params.filter.organizerId.trim(),
    );
    final from = filter.startFrom;
    final to = filter.startTo;
    if (filter.query.length > EventRules.queryMaxLength ||
        (filter.organizerId.isNotEmpty &&
            !_uuid.hasMatch(filter.organizerId)) ||
        (from != null && to != null && to.isBefore(from))) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 422,
          errorCode: 'VALIDATION_ERROR',
          details: const FailureDetails(statusCode: 422),
        ),
      );
    }
    final result = await _repository.list(
      page: params.page < 1 ? 1 : params.page,
      filter: filter,
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => EventUseCaseEvent.failure(
            'list',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (page) => EventUseCaseEvent.success(
            'list',
            properties: {
              'items': page.items.length,
              'filters': filter.activeCount,
              'searched': filter.query.isNotEmpty,
            },
          ),
        ),
      ),
    );
    return result;
  }
}
