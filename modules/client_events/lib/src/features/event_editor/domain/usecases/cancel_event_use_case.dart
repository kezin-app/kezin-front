import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_cancel_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_cancel_reason_required_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_cancel_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class CancelEventParams extends Equatable {
  const CancelEventParams({
    required this.eventId,
    required this.reason,
    this.text = '',
  });

  final String eventId;
  final CancelReason reason;
  final String text;

  @override
  List<Object?> get props => [eventId, reason, text];
}

/// Cancels an event with a reason (BRQ-04 S3): `other` needs text of 1-500
/// characters, otherwise the reason is sent without text. Nothing is sent
/// when the reason is incomplete (AC7).
@lazySingleton
class CancelEventUseCase extends UseCase<EventCancelResult, CancelEventParams> {
  CancelEventUseCase(this._repository);

  static const textMax = 500;

  final EventCancelRepository _repository;

  @override
  FutureEither<EventCancelResult> call(CancelEventParams params) {
    final text = params.text.trim();
    final isOther = params.reason == CancelReason.other;
    if (isOther && (text.isEmpty || text.length > textMax)) {
      return Future.value(
        Left(EventCancelReasonRequiredFailure(source: '$runtimeType')),
      );
    }
    return _repository.cancel(
      params.eventId,
      reason: params.reason,
      text: isOther ? text : null,
    );
  }
}
