import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Cancels a pending join request for other modules (the request detail of
/// My requests): the same cancellation as the event page, counted the same
/// way.
@LazySingleton(as: JoinRequestCanceller)
class UseCaseJoinRequestCanceller implements JoinRequestCanceller {
  UseCaseJoinRequestCanceller(this._cancel);

  final CancelJoinRequestUseCase _cancel;

  @override
  FutureEither<Unit> cancel(String eventId) async =>
      (await _cancel(EventIdParams(eventId))).map((_) => unit);
}
