import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/participation_effects.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/event_page_fixtures.dart';
import '../support/participation_harness.dart';

void main() {
  usePackageAssets();

  late ParticipationHarness harness;

  setUpAll(ParticipationHarness.registerFallbacks);

  setUp(() {
    harness = ParticipationHarness();
    when(
      () => harness.getMine(any()),
    ).thenAnswer((_) async => Right(myParticipation()));
  });

  tearDown(() => harness.dispose());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      harness.app(home: const ParticipationEffects(child: SizedBox())),
    );
    harness.eventPage.add(const EventPageEvent.started());
    await tester.pump();
    await tester.pump();
  }

  testWidgets("a signed-in viewer's page reads the own participation", (
    tester,
  ) async {
    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => Right(eventDetail(viewer: viewerState())),
    );

    await pump(tester);

    verify(() => harness.getMine(any())).called(1);
    expect(harness.participation.state.loaded, isTrue);
  });

  testWidgets("a guest's page makes no participation request", (tester) async {
    when(
      () => harness.getEventPage(any()),
    ).thenAnswer((_) async => Right(eventDetail()));

    await pump(tester);

    verifyNever(() => harness.getMine(any()));
  });

  testWidgets('a refresh does not read the participation again', (
    tester,
  ) async {
    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => Right(eventDetail(viewer: viewerState())),
    );
    await pump(tester);

    harness.eventPage.add(const EventPageEvent.refreshed());
    await tester.pump();
    await tester.pump();

    verify(() => harness.getMine(any())).called(1);
  });

  testWidgets('a refresh keeps the page when it fails, drops it when gone', (
    tester,
  ) async {
    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => Right(eventDetail()),
    );
    await pump(tester);

    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    harness.eventPage.add(const EventPageEvent.refreshed());
    await tester.pump();
    await tester.pump();
    expect(harness.eventPage.state.event?.joinedCount, 4);

    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => const Left(EventNotFoundFailure(source: 't')),
    );
    harness.eventPage.add(const EventPageEvent.refreshed());
    await tester.pump();
    await tester.pump();
    expect(harness.eventPage.state.event, isNull);
    expect(harness.eventPage.state.status.isError, isTrue);
  });

  testWidgets('a refresh updates the counts in place', (tester) async {
    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => Right(eventDetail()),
    );
    await pump(tester);

    when(() => harness.getEventPage(any())).thenAnswer(
      (_) async => Right(eventDetail(joinedCount: 5)),
    );
    harness.eventPage.add(const EventPageEvent.refreshed());
    await tester.pump();
    await tester.pump();

    expect(harness.eventPage.state.event?.joinedCount, 5);
    expect(JoinAvailability.fromKey('join'), JoinAvailability.join);
  });
}
