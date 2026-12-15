import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_page_fixtures.dart';

class _MockUseCase extends Mock implements GetEventPageUseCase {}

void main() {
  late _MockUseCase useCase;

  setUpAll(() => registerFallbackValue(const GetEventPageParams('x')));

  setUp(() => useCase = _MockUseCase());

  EventPageBloc build() {
    final bloc = EventPageBloc('e-1', useCase);
    addTearDown(bloc.close);
    return bloc;
  }

  void answerWith(Either<Failure, EventPageDetail> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  test(
    'asks the use case for its own event id: loading, then success',
    () async {
      answerWith(Right(eventDetail()));
      final bloc = build();
      final states = <EventPageState>[];
      bloc.stream.listen(states.add);

      bloc.add(const EventPageEvent.started());
      await bloc.stream.firstWhere((s) => s.status.isSuccess);

      expect(states.first.status.isLoading, isTrue);
      expect(bloc.state.event, eventDetail());
      verify(() => useCase(const GetEventPageParams('e-1'))).called(1);
    },
  );

  test('a failure shows the error and Retry reloads', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const EventPageEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);
    expect(bloc.state.event, isNull);

    answerWith(Right(eventDetail()));
    bloc.add(const EventPageEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    expect(bloc.state.event, eventDetail());
    verify(() => useCase(any())).called(2);
  });

  test('Retry keeps the error with Retry loading until the answer', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const EventPageEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);

    final completer = Completer<Either<Failure, EventPageDetail>>();
    when(() => useCase(any())).thenAnswer((_) => completer.future);
    bloc.add(const EventPageEvent.retried());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status.isError, isTrue);
    expect(bloc.state.retrying, isTrue);

    completer.complete(Right(eventDetail()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    expect(bloc.state.retrying, isFalse);
  });

  test('a failed retry shows the new error without loading', () async {
    answerWith(const Left(NoConnectionFailure(source: 'test')));
    final bloc = build()..add(const EventPageEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isError);

    answerWith(const Left(UnknownFailure(source: 'test')));
    bloc.add(const EventPageEvent.retried());
    await bloc.stream.firstWhere(
      (s) => !s.retrying && s.status is ErrorStateStatus,
    );

    expect(
      (bloc.state.status as ErrorStateStatus).failure,
      isA<UnknownFailure>(),
    );
  });

  test('an unknown event leaves no stale event', () async {
    answerWith(Right(eventDetail()));
    final bloc = build()..add(const EventPageEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    answerWith(const Left(EventNotFoundFailure(source: 'test')));
    bloc.add(const EventPageEvent.retried());
    await bloc.stream.firstWhere((s) => s.status.isError);

    expect(bloc.state.event, isNull);
  });

  test('a second request while one runs is dropped', () async {
    final completer = Completer<Either<Failure, EventPageDetail>>();
    when(() => useCase(any())).thenAnswer((_) => completer.future);
    final bloc = build()
      ..add(const EventPageEvent.started())
      ..add(const EventPageEvent.retried());
    await Future<void>.delayed(Duration.zero);
    completer.complete(Right(eventDetail()));
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    verify(() => useCase(any())).called(1);
  });

  test('a new viewer reloads at once and an answer for the old one is '
      'discarded', () async {
    final guestAnswer = Completer<Either<Failure, EventPageDetail>>();
    when(() => useCase(any())).thenAnswer((_) => guestAnswer.future);
    final bloc = build()..add(const EventPageEvent.started());
    await Future<void>.delayed(Duration.zero);

    when(() => useCase(any())).thenAnswer(
      (_) async => Right(eventDetail(joinedCount: 7)),
    );
    bloc.add(const EventPageEvent.viewerChanged());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);
    guestAnswer.complete(Right(eventDetail(joinedCount: 2)));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.event?.joinedCount, 7);
    verify(() => useCase(any())).called(2);
  });

  test('a loaded page drops the old view while it reloads', () async {
    answerWith(Right(eventDetail()));
    final bloc = build()..add(const EventPageEvent.started());
    await bloc.stream.firstWhere((s) => s.status.isSuccess);

    final completer = Completer<Either<Failure, EventPageDetail>>();
    when(() => useCase(any())).thenAnswer((_) => completer.future);
    bloc.add(const EventPageEvent.viewerChanged());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status.isLoading, isTrue);
    expect(bloc.state.event, isNull);
  });
}
