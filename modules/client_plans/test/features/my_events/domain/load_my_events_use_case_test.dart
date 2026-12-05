import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/repositories/plans_repository.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_my_events_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepository extends Mock implements PlansRepository {}

class _MockDrafts extends Mock implements MyEventDraftsSource {}

PlanItem _item(String id, DateTime start) => PlanItem(
  eventId: id,
  title: 'Event $id',
  role: PlanRole.participant,
  nextAction: PlanNextAction.none,
  startAt: start,
);

void main() {
  late _MockRepository repository;
  late _MockDrafts drafts;
  late LoadMyEventsUseCase useCase;
  const params = LoadMyEventsParams(PlanSection.upcoming, 'u-1');
  final early = _item('a', DateTime.utc(2026, 12, 5));
  final late = _item('b', DateTime.utc(2026, 12, 9));

  setUp(() {
    repository = _MockRepository();
    drafts = _MockDrafts();
    useCase = LoadMyEventsUseCase(repository, drafts);
    when(() => drafts.read('u-1')).thenAnswer((_) async => null);
  });

  test(
    'the Draft of the device joins the upcoming list by start time',
    () async {
      when(
        () => repository.listMyEvents(PlanSection.upcoming),
      ).thenAnswer((_) async => Right([early, late]));
      when(() => drafts.read('u-1')).thenAnswer(
        (_) async =>
            MyEventDraft(title: 'Chess', startAt: DateTime.utc(2026, 12, 7)),
      );

      final list = (await useCase(params)).getOrElse(
        () => const MyEventsList(items: []),
      );

      expect(list.items.map((i) => i.eventId), ['a', '', 'b']);
      expect(list.items[1].isDeviceDraft, isTrue);
      expect(list.fromCache, isFalse);
    },
  );

  test('a Draft without a start goes last', () async {
    when(
      () => repository.listMyEvents(PlanSection.upcoming),
    ).thenAnswer((_) async => Right([early]));
    when(
      () => drafts.read('u-1'),
    ).thenAnswer((_) async => const MyEventDraft(title: 'Idea'));

    final list = (await useCase(params)).getOrElse(
      () => const MyEventsList(items: []),
    );

    expect(list.items.last.isDeviceDraft, isTrue);
  });

  test('the past list has no Draft', () async {
    when(
      () => repository.listMyEvents(PlanSection.past),
    ).thenAnswer((_) async => Right([early]));

    await useCase(const LoadMyEventsParams(PlanSection.past, 'u-1'));

    verifyNever(() => drafts.read(any()));
  });

  test('without a network the cached list is shown', () async {
    when(() => repository.listMyEvents(PlanSection.upcoming)).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    when(
      () => repository.cached(PlanSection.upcoming),
    ).thenReturn(Right([early]));

    final list = (await useCase(params)).getOrElse(
      () => const MyEventsList(items: []),
    );

    expect(list.fromCache, isTrue);
    expect(list.items, [early]);
  });

  test('without a network and without a cache it is a failure', () async {
    when(() => repository.listMyEvents(PlanSection.upcoming)).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    when(
      () => repository.cached(PlanSection.upcoming),
    ).thenReturn(const Right(null));

    expect((await useCase(params)).isLeft(), isTrue);
  });

  test('a refusal of the server is not hidden by the cache', () async {
    when(() => repository.listMyEvents(PlanSection.upcoming)).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );
    when(
      () => repository.cached(PlanSection.upcoming),
    ).thenReturn(Right([early]));

    expect((await useCase(params)).isLeft(), isTrue);
  });
}
