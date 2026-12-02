import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_cancel_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_cancel_reason_required_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_cancel_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/cancel_event_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCancels extends Mock implements EventCancelRepository {}

void main() {
  late _MockCancels cancels;
  late CancelEventUseCase useCase;

  setUpAll(() => registerFallbackValue(CancelReason.other));

  setUp(() {
    cancels = _MockCancels();
    useCase = CancelEventUseCase(cancels);
    when(
      () => cancels.cancel(
        any(),
        reason: any(named: 'reason'),
        text: any(named: 'text'),
      ),
    ).thenAnswer(
      (_) async => const Right(EventCancelResult(countedInReputation: false)),
    );
  });

  test(
    'a listed reason is sent without text, even if text was typed',
    () async {
      await useCase(
        const CancelEventParams(
          eventId: 'e-1',
          reason: CancelReason.venueUnavailable,
          text: 'ignored',
        ),
      );

      verify(
        () => cancels.cancel(
          'e-1',
          reason: CancelReason.venueUnavailable,
        ),
      ).called(1);
    },
  );

  test('Other needs text and sends it trimmed (AC7)', () async {
    await useCase(
      const CancelEventParams(
        eventId: 'e-1',
        reason: CancelReason.other,
        text: ' Sick ',
      ),
    );

    verify(
      () => cancels.cancel('e-1', reason: CancelReason.other, text: 'Sick'),
    ).called(1);
  });

  test('Other without text sends nothing', () async {
    final result = await useCase(
      const CancelEventParams(
        eventId: 'e-1',
        reason: CancelReason.other,
        text: '  ',
      ),
    );

    expect(
      result.swap().getOrElse(() => throw StateError('ok')),
      isA<EventCancelReasonRequiredFailure>(),
    );
    verifyNever(
      () => cancels.cancel(
        any(),
        reason: any(named: 'reason'),
        text: any(named: 'text'),
      ),
    );
  });
}
