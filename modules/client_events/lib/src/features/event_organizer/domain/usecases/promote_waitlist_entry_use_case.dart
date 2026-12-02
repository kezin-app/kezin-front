import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class PromoteWaitlistEntryParams extends Equatable {
  const PromoteWaitlistEntryParams({
    required this.eventId,
    required this.entryId,
  });

  final String eventId;
  final String entryId;

  @override
  List<Object?> get props => [eventId, entryId];
}

/// Promotes one chosen waiting person out of order (BRQ-05 R2, R5); the
/// server never overbooks and logs the action.
@lazySingleton
class PromoteWaitlistEntryUseCase
    extends UseCase<Unit, PromoteWaitlistEntryParams> {
  PromoteWaitlistEntryUseCase(this._repository);

  final EventRosterRepository _repository;

  @override
  FutureEither<Unit> call(PromoteWaitlistEntryParams params) =>
      _repository.promote(params.eventId, params.entryId);
}
