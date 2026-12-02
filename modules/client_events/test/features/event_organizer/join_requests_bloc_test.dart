import 'package:client_events/src/features/event_organizer/domain/entities/join_request.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_decision.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_outcome.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_not_pending_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/decide_join_request_use_case.dart';
import 'package:client_events/src/features/event_organizer/domain/usecases/list_join_requests_use_case.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/join_requests/join_requests_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockList extends Mock implements ListJoinRequestsUseCase {}

class _MockDecide extends Mock implements DecideJoinRequestUseCase {}

const _aida = JoinRequest(participationId: 'p-1', name: 'Aida');
const _bek = JoinRequest(participationId: 'p-2', name: 'Bek');

void main() {
  late _MockList list;
  late _MockDecide decide;

  setUpAll(
    () => registerFallbackValue(
      const DecideJoinRequestParams(
        eventId: 'x',
        participationId: 'x',
        approve: true,
      ),
    ),
  );

  setUp(() {
    list = _MockList();
    decide = _MockDecide();
    when(() => list('e-1')).thenAnswer(
      (_) async => const Right([_aida, _bek]),
    );
  });

  Future<JoinRequestsBloc> opened() async {
    final bloc = JoinRequestsBloc('e-1', list, decide)
      ..add(const JoinRequestsEvent.started());
    addTearDown(bloc.close);
    await Future<void>.delayed(Duration.zero);
    return bloc;
  }

  test(
    'approving removes the row and reports a waitlisted outcome (A5)',
    () async {
      when(() => decide(any())).thenAnswer(
        (_) async => const Right(
          JoinRequestDecision(
            outcome: JoinRequestOutcome.waitlisted,
            waitlistPosition: 1,
          ),
        ),
      );
      final bloc = await opened();

      bloc.add(const JoinRequestsEvent.decided(request: _aida, approve: true));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.requests, [_bek]);
      expect(
        bloc.state.notice?.decision.outcome,
        JoinRequestOutcome.waitlisted,
      );
      verify(
        () => decide(
          const DecideJoinRequestParams(
            eventId: 'e-1',
            participationId: 'p-1',
            approve: true,
          ),
        ),
      ).called(1);
    },
  );

  test('a request decided meanwhile reloads the list', () async {
    when(() => decide(any())).thenAnswer(
      (_) async => const Left(JoinRequestNotPendingFailure(source: 'test')),
    );
    final bloc = await opened();

    bloc.add(const JoinRequestsEvent.decided(request: _aida, approve: false));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.failure, isA<JoinRequestNotPendingFailure>());
    verify(() => list('e-1')).called(2);
  });
}
