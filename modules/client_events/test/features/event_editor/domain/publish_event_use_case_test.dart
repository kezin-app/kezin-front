import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/publish_declined_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_publish_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/publish_event_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_editor_fixtures.dart';

class _MockGate extends Mock implements BeforeFirstJoinGate {}

class _MockCatalogs extends Mock implements CatalogRepository {}

class _MockPublisher extends Mock implements EventPublishRepository {}

class _MockDrafts extends Mock implements EventDraftRepository {}

class _MockAnalytics extends Mock implements AnalyticsProvider {}

const _city = CatalogCity(
  id: 'city-1',
  slug: 'almaty',
  name: 'Almaty',
  isDefault: true,
);

void main() {
  late _MockGate gate;
  late _MockCatalogs catalogs;
  late _MockPublisher publisher;
  late _MockDrafts drafts;
  late _MockAnalytics analytics;
  late PublishEventUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const EventDraft());
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(AcknowledgmentKind.organizer);
  });

  setUp(() {
    gate = _MockGate();
    catalogs = _MockCatalogs();
    publisher = _MockPublisher();
    drafts = _MockDrafts();
    analytics = _MockAnalytics();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    when(() => gate.ensure(any())).thenAnswer((_) async => const Right(true));
    when(
      () => catalogs.categories(languageCode: any(named: 'languageCode')),
    ).thenAnswer((_) async => const Right([]));
    when(
      () => catalogs.cities(languageCode: any(named: 'languageCode')),
    ).thenAnswer((_) async => const Right([_city]));
    when(
      () => publisher.create(any(), cityId: any(named: 'cityId')),
    ).thenAnswer(
      (_) async =>
          const Right(PublishResult(eventId: 'e-1', underReview: false)),
    );
    when(() => drafts.clear(any())).thenAnswer((_) async => const Right(unit));
    useCase = PublishEventUseCase(gate, catalogs, publisher, drafts);
  });

  PublishEventParams params([EventDraft? draft]) => PublishEventParams(
    ownerId: 'u-1',
    draft: draft ?? validDraft(),
    languageCode: 'en',
    now: testNow,
  );

  test(
    'publishes a valid Draft, clears it and counts create and publish',
    () async {
      final result = await useCase(params());

      expect(
        result,
        const Right<Failure, PublishResult>(
          PublishResult(eventId: 'e-1', underReview: false),
        ),
      );
      verify(() => gate.ensure(AcknowledgmentKind.organizer)).called(1);
      verify(() => publisher.create(any(), cityId: 'city-1')).called(1);
      verify(() => drafts.clear('u-1')).called(1);
      final names = verify(() => analytics.track(captureAny())).captured
          .map((event) => (event as AnalyticsEvent).name)
          .toList();
      expect(names, containsAll(['create', 'publish']));
    },
  );

  test('an invalid Draft sends nothing and lists the issues', () async {
    final result = await useCase(params(const EventDraft(title: 'abc')));

    final failure = result.swap().getOrElse(() => throw StateError('ok'));
    expect(failure, isA<EventDraftInvalidFailure>());
    expect(
      (failure as EventDraftInvalidFailure).issues[EventDraftField.title],
      EventDraftIssue.tooShort,
    );
    verifyNever(() => gate.ensure(any()));
    verifyNever(() => publisher.create(any(), cityId: any(named: 'cityId')));
  });

  test(
    'an address without a map point cannot be published (BRQ-14 AC9)',
    () async {
      final result = await useCase(
        params(
          validDraft().copyWith(
            location: const DraftLocation(address: 'Abay 10'),
          ),
        ),
      );

      final failure = result.swap().getOrElse(() => throw StateError('ok'));
      expect(
        (failure as EventDraftInvalidFailure).issues[EventDraftField.location],
        EventDraftIssue.pointMissing,
      );
    },
  );

  test(
    'backing out of the acknowledgment keeps the Draft (BRQ-01 A21)',
    () async {
      when(() => gate.ensure(any()))
          .thenAnswer((_) async => const Right(false));

      final result = await useCase(params());

      expect(
        result.swap().getOrElse(() => throw StateError('ok')),
        isA<PublishDeclinedFailure>(),
      );
      verifyNever(() => publisher.create(any(), cityId: any(named: 'cityId')));
      verifyNever(() => drafts.clear(any()));
    },
  );

  test('a gate that cannot read the state is a failure', () async {
    when(() => gate.ensure(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'gate')),
    );

    final result = await useCase(params());

    expect(result.isLeft(), isTrue);
    verifyNever(() => publisher.create(any(), cityId: any(named: 'cityId')));
  });

  test('a server failure keeps the Draft and counts only create', () async {
    when(
      () => publisher.create(any(), cityId: any(named: 'cityId')),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'api')));

    final result = await useCase(params());

    expect(result.isLeft(), isTrue);
    verifyNever(() => drafts.clear(any()));
    final names = verify(() => analytics.track(captureAny())).captured
        .map((event) => (event as AnalyticsEvent).name)
        .toList();
    expect(names, ['create']);
  });

  test('without any city nothing is published', () async {
    when(
      () => catalogs.cities(languageCode: any(named: 'languageCode')),
    ).thenAnswer((_) async => const Right([]));

    expect((await useCase(params())).isLeft(), isTrue);
    verifyNever(() => publisher.create(any(), cityId: any(named: 'cityId')));
  });
}
