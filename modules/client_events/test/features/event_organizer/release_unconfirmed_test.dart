import 'package:client_events/src/features/event_organizer/domain/entities/release_result.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/release_not_yet_allowed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/event_roster_repository.dart';
import 'package:client_events/src/features/event_organizer/domain/rules/release_window.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/release_unconfirmed_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRoster extends Mock implements EventRosterRepository {}

void main() {
  final start = DateTime.utc(2026, 12, 5, 12);

  group('ReleaseWindow (BRQ-05 S4 step 3, R8, AC11)', () {
    test('opens at start minus 2 hours and closes at the start', () {
      expect(
        ReleaseWindow.isOpen(start, start.subtract(const Duration(hours: 3))),
        isFalse,
      );
      expect(
        ReleaseWindow.isOpen(start, start.subtract(const Duration(hours: 2))),
        isTrue,
      );
      expect(
        ReleaseWindow.isOpen(start, start.subtract(const Duration(minutes: 1))),
        isTrue,
      );
      expect(ReleaseWindow.isOpen(start, start), isFalse);
    });

    test('an unknown start never opens it', () {
      expect(ReleaseWindow.isOpen(null, start), isFalse);
    });
  });

  group('ReleaseUnconfirmedUseCase', () {
    late _MockRoster roster;

    setUp(() {
      roster = _MockRoster();
      when(() => roster.releaseUnconfirmed('e-1')).thenAnswer(
        (_) async => const Right(ReleaseResult(released: 2, promoted: 1)),
      );
    });

    test('before start minus 2 hours nothing is sent', () async {
      final result = await ReleaseUnconfirmedUseCase(roster)(
        ReleaseUnconfirmedParams(
          eventId: 'e-1',
          startAt: start,
          now: start.subtract(const Duration(hours: 5)),
        ),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('ok')),
        isA<ReleaseNotYetAllowedFailure>(),
      );
      verifyNever(() => roster.releaseUnconfirmed(any()));
    });

    test('inside the window the seats are released', () async {
      final result = await ReleaseUnconfirmedUseCase(roster)(
        ReleaseUnconfirmedParams(
          eventId: 'e-1',
          startAt: start,
          now: start.subtract(const Duration(hours: 1)),
        ),
      );

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const ReleaseResult(released: 2, promoted: 1),
      );
    });
  });
}
