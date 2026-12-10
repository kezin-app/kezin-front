import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_ui_support.dart';

const _member = ClientViewer.signedIn();
const _en = Locale('en');

/// The load states of the event page (BRQ-05 A12, NFR-08: every screen has
/// loading, error, no-network and retry states; BRQ-03 A8).
void main() {
  final l10n = l10nOf(_en);

  testWidgets('first load: the loading state, then the page', (tester) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    eventWorld.seedEvent();
    FakeCallControl.instance.hold(FakeEventPageRemoteDataSource.getEventOp);
    await pumpClientRoutes(
      tester,
      routes: eventPageRoutes,
      path: '/event/e-1',
    );
    expect(textOf(l10n.eventPageLoadingTitle), findsOneWidget);
    expect(find.text('Sunday hike to Kok-Zhailau'), findsNothing);
    expect(buttonLabelled(l10n.eventActionJoin), findsNothing);
    FakeCallControl.instance.release(FakeEventPageRemoteDataSource.getEventOp);
    await settleClient(tester);
    expect(textOf(l10n.eventPageLoadingTitle), findsNothing);
    expect(find.text('Sunday hike to Kok-Zhailau'), findsWidgets);
  });

  testWidgets('no network: the offline state with Retry and Back, Retry '
      'recovers', (tester) async {
    await openEventPage(
      tester,
      viewer: _member,
      arrange: () => FakeCallControl.instance.failNextOffline(
        FakeEventPageRemoteDataSource.getEventOp,
      ),
    );
    expect(textOf(l10n.eventPageOfflineTitle), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageRetry), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageBack), findsOneWidget);
    expect(find.text('Sunday hike to Kok-Zhailau'), findsNothing);
    await tapAndSettle(tester, buttonLabelled(l10n.eventPageRetry));
    expect(find.text('Sunday hike to Kok-Zhailau'), findsWidgets);
    expect(textOf(l10n.eventPageOfflineTitle), findsNothing);
  });

  testWidgets('a server error: the error state with Retry and Back', (
    tester,
  ) async {
    await openEventPage(
      tester,
      viewer: _member,
      arrange: () => FakeCallControl.instance.failNext(
        FakeEventPageRemoteDataSource.getEventOp,
      ),
    );
    expect(textOf(l10n.eventPageErrorTitle), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageRetry), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageBack), findsOneWidget);
    expect(find.text('Sunday hike to Kok-Zhailau'), findsNothing);
  });

  testWidgets('too many requests: the rate limit state with Retry and Back', (
    tester,
  ) async {
    await openEventPage(
      tester,
      viewer: _member,
      arrange: () => FakeCallControl.instance.failNext(
        FakeEventPageRemoteDataSource.getEventOp,
        statusCode: 429,
        errorCode: 'RATE_LIMITED',
      ),
    );
    expect(textOf(l10n.eventPageRateLimitedTitle), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageRetry), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageBack), findsOneWidget);
  });

  testWidgets('event not found: Back only, no Retry (BRQ-03 A8)', (
    tester,
  ) async {
    await openEventPage(
      tester,
      viewer: _member,
      seed: (world) => world.seedEvent(eventId: 'other'),
    );
    expect(textOf(l10n.eventPageNotFoundTitle), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageBack), findsOneWidget);
    expect(buttonLabelled(l10n.eventPageRetry), findsNothing);
  });

  testWidgets('the same for a guest: not found for an event that is not '
      'visible', (tester) async {
    await openEventPage(
      tester,
      viewer: ClientViewer.guest,
      seed: (world) => world.seedEvent(state: 'hidden'),
    );
    expect(textOf(l10n.eventPageNotFoundTitle), findsOneWidget);
    expect(buttonLabelled(l10n.eventActionJoin), findsNothing);
    expect(iconButtonLabelled(l10n.eventSaveAdd), findsNothing);
  });

  testWidgets('a reload that fails after an action keeps the page and its '
      'new state', (tester) async {
    await openEventPage(tester, viewer: _member);
    FakeCallControl.instance.failNextOffline(
      FakeEventPageRemoteDataSource.getEventOp,
    );
    await tapAndSettle(tester, buttonLabelled(l10n.eventActionJoin));
    expect(textOf(l10n.eventActionGoing), findsOneWidget);
    expect(find.text('Sunday hike to Kok-Zhailau'), findsWidgets);
    expect(textOf(l10n.eventPageOfflineTitle), findsNothing);
  });

  testWidgets('the page needs no request of the unfaked modules for a '
      'member', (tester) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    eventWorld.seedEvent(relation: FakeEventRelation.going);
    await pumpClientRoutes(
      tester,
      routes: eventPageRoutes,
      path: '/event/e-1',
    );
    expect(env.apiRequestsWithoutFake, isEmpty);
  });
}
