// No overflow or other Flutter exception on the narrow phone (320 x 640) and
// at large text (200 % at 360 x 800), in en, ru and kk, with long realistic
// data: the feed with every card state, the empty city, the error and offline
// states, and the accessibility guidelines (NFR-06).
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../support/feed_ui_harness.dart';

const _longTitle =
    'Очень длинное название встречи любителей настольных игр и прогулок, '
    'которое не помещается в две строки на узком экране';

List<FakeFeedEvent> _longEvents() => [
  for (final (i, status) in [
    (null, null, false),
    ('going', null, false),
    ('pending', null, false),
    (null, 4, true),
    (null, null, true),
  ].indexed)
    FakeFeedEvent(
      id: 'e$i',
      title: '$_longTitle $i',
      startAt: feedStart(days: i),
      timeGroup: ['today', 'tomorrow', 'this_weekend', 'later', 'later'][i],
      viewerParticipation: status.$1,
      viewerWaitlistPosition: status.$2,
      isFull: status.$3,
      joinedCount: status.$3 ? 9 : 2,
      restrictionLabel: 'Только для женщин от 18 до 35 лет',
      districtName: 'Бостандыкский район',
      locationLabel: 'Парк имени Первого Президента Республики Казахстан',
      organizerName: 'Организатор с очень длинным именем и фамилией',
      organizerCommercial: i.isEven,
      organizerAttendancePercent: i.isOdd ? null : 87,
      categoryName: 'Активный отдых и путешествия',
    ),
];

void main() {
  for (final viewer in [ClientViewer.guest, const ClientViewer.signedIn()]) {
    group('as ${viewer.label}', () {
      testClientLayouts('the feed with every card state', (
        tester,
        layout,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        sl<FakeFeedRemoteDataSource>().seed(_longEvents());
        await layout.pump(tester, routes: feedTestRoutes, path: feedTestPath);
        // At large text the header, chips and sections push the first card
        // below the fold: the feed scrolls to it.
        await scrollFeedTo(tester, find.byType(KezinEventCard));
        expect(find.byType(KezinEventCard), findsWidgets);
      });

      testClientLayouts('the empty city with places', (tester, layout) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        sl<FakePopularPlacesRemoteDataSource>().seed([
          (
            id: 'p1',
            name: 'Центральный парк культуры и отдыха имени Первого Президента',
            kind: 'Спорт и активный отдых',
            street: 'проспект Аль-Фараби, 77/7, Алматы, Казахстан',
          ),
        ]);
        await layout.pump(tester, routes: feedTestRoutes, path: feedTestPath);
        expect(find.byType(KezinLocationCard), findsOneWidget);
      });

      testClientLayouts('the error and the offline states', (
        tester,
        layout,
      ) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        FakeCallControl.instance.failNextOffline(
          FakeFeedRemoteDataSource.listOp,
        );
        await layout.pump(tester, routes: feedTestRoutes, path: feedTestPath);
        final l10n = await feedL10n(layout.locale);
        expect(find.text(l10n.feedOfflineTitle), findsOneWidget);
      });
    });
  }

  testWidgets('the feed meets the accessibility guidelines', (tester) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    sl<FakeFeedRemoteDataSource>().seed(_longEvents());
    await pumpFeed(tester);
    await expectAccessibilityGuidelines(tester);
  });
}
