// A refresh that fails while a list is on screen keeps the list and tells
// the failure with a snackbar (BRQ-08 A9; the pass's rule: a refresh failure
// keeps the content), for Upcoming, Past and Saved.
import 'package:client_plans/client_plans.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/my_events_host.dart';

const _member = ClientViewer.signedIn();
final _start = DateTime.utc(2030, 6, 12, 14);

Future<void> _pull(WidgetTester tester) async {
  await tester.fling(
    find.byType(Scrollable).hitTestable().first,
    const Offset(0, 400),
    1000,
  );
  await settleClient(tester);
}

void main() {
  late ClientPlansLocalizations l10n;

  setUp(() async {
    l10n = await plansL10n(const Locale('en'));
  });

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settleClient(tester);
  }

  for (final section in ['upcoming', 'past']) {
    testWidgets('$section: a refresh that fails keeps the list and shows a '
        'snackbar', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      fakePlans.seed(section, [
        FakePlanItem.of(
          eventId: 'a',
          title: 'Board games',
          startAt: _start,
          relation: FakePlanRelation.going,
          state: section == 'past' ? 'completed' : 'published',
        ),
      ]);
      await pumpMyEvents(tester);
      if (section == 'past') await openTab(tester, l10n.planTabPast);
      expect(find.text('Board games'), findsOneWidget);
      FakeCallControl.instance.failNext(FakePlansRemoteDataSource.listOp);
      await _pull(tester);
      expect(find.text('Board games'), findsOneWidget);
      expect(find.byType(KezinStateView), findsNothing);
      expect(find.text(l10n.planLoadErrorTitle), findsOneWidget);
    });
  }

  testWidgets('saved: a refresh that fails keeps the list and shows a '
      'snackbar', (tester) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    fakeSaved.seed([
      FakeSavedEvent(eventId: 's', title: 'Photo walk', startAt: _start),
    ]);
    await pumpMyEvents(tester);
    await openTab(tester, l10n.planTabSaved);
    expect(find.text('Photo walk'), findsOneWidget);
    FakeCallControl.instance.failNext(FakeSavedEventsRemoteDataSource.listOp);
    await _pull(tester);
    expect(find.text('Photo walk'), findsOneWidget);
    expect(find.byType(KezinStateView), findsNothing);
    expect(find.text(l10n.planLoadErrorTitle), findsOneWidget);
  });

  testWidgets('saved: an offline refresh keeps the list and says so', (
    tester,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    fakeSaved.seed([
      FakeSavedEvent(eventId: 's', title: 'Photo walk', startAt: _start),
    ]);
    await pumpMyEvents(tester);
    await openTab(tester, l10n.planTabSaved);
    FakeCallControl.instance.failNextOffline(
      FakeSavedEventsRemoteDataSource.listOp,
    );
    await _pull(tester);
    expect(find.text('Photo walk'), findsOneWidget);
    expect(find.text(l10n.planOfflineDescription), findsOneWidget);
  });
}
