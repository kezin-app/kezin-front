import 'package:client_events/src/features/event_organizer/domain/entities/release_result.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/release_not_yet_allowed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:client_events/src/features/event_organizer/domain/rules/release_window.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ReleaseUnconfirmedParams extends Equatable {
  const ReleaseUnconfirmedParams({
    required this.eventId,
    required this.startAt,
    this.now,
  });

  final String eventId;
  final DateTime? startAt;

  /// The clock; replaced in tests.
  final DateTime? now;

  @override
  List<Object?> get props => [eventId, startAt, now];
}

/// Moves the unconfirmed participants to the waitlist order (BRQ-05 S4 step
/// 3, R8, AC11): only from start − 2 h; before that nothing is sent.
@lazySingleton
class ReleaseUnconfirmedUseCase
    extends UseCase<ReleaseResult, ReleaseUnconfirmedParams> {
  ReleaseUnconfirmedUseCase(this._repository);

  final EventRosterRepository _repository;

  @override
  FutureEither<ReleaseResult> call(ReleaseUnconfirmedParams params) {
    final now = params.now ?? DateTime.now().toUtc();
    if (!ReleaseWindow.isOpen(params.startAt, now)) {
      return Future.value(
        Left(ReleaseNotYetAllowedFailure(source: '$runtimeType')),
      );
    }
    return _repository.releaseUnconfirmed(params.eventId);
  }
}
