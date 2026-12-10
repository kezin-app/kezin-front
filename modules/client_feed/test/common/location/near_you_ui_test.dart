// "Near you" and the location permission states (BRQ-03 S6, R8, AC11;
// BRQ-01 S7, A17, AC12; BRQ-14 location; spec 103-9): the explanation
// sheet, the system dialog, the district picker and the settings banner, on
// the real bloc, use cases and repositories over the fake location
// platform. The feed does not place these parts yet (see the skipped test).
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_settings_banner.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/feed_ui_harness.dart';
import '../../support/near_you_harness.dart';

const _viewers = [ClientViewer.guest, ClientViewer.signedIn()];

FakeLocationPlatform get _platform => sl<FakeLocationPlatform>();

int _calls(String op) => FakeCallControl.instance.calls(op);

Future<void> _tapEntry(WidgetTester tester) async {
  await tester.tap(find.byKey(nearYouEntryKey));
  await settleClient(tester);
}

void main() {
  for (final viewer in _viewers) {
    group('as ${viewer.label}', () {
      Future<ClientFeedLocalizations> start(
        WidgetTester tester, {
        Locale locale = const Locale('en'),
      }) async {
        final env = await ClientFakeEnvironment.create(viewer: viewer);
        addTearDown(env.dispose);
        await pumpNearYou(tester, locale: locale);
        return feedL10n(locale);
      }

      testWidgets('opening the app asks nothing: no sheet, no OS dialog '
          '(AC12)', (tester) async {
        final l10n = await start(tester);
        expect(find.text(l10n.nearYouExplanationTitle), findsNothing);
        expect(_calls(FakeLocationPlatform.requestOp), 0);
        expect(_calls(FakeLocationPlatform.readOp), 0);
        expect(nearYouState(tester).selection, isA<NearYouNothing>());
      });

      for (final locale in clientTestLocales) {
        testWidgets('the first use shows the explanation (consent C2) first, '
            '${locale.languageCode}', (tester) async {
          final l10n = await start(tester, locale: locale);
          await _tapEntry(tester);
          expect(find.text(l10n.nearYouExplanationTitle), findsOneWidget);
          expect(find.text(l10n.nearYouExplanationBody), findsOneWidget);
          expect(find.text(l10n.nearYouExplanationAllow), findsOneWidget);
          expect(find.text(l10n.nearYouExplanationNotNow), findsOneWidget);
          expect(
            _calls(FakeLocationPlatform.requestOp),
            0,
            reason: 'the OS dialog follows only after "Allow"',
          );
        });
      }

      testWidgets('"Not now" closes the sheet and nothing else happens', (
        tester,
      ) async {
        final l10n = await start(tester);
        await _tapEntry(tester);
        await tester.tap(find.text(l10n.nearYouExplanationNotNow));
        await settleClient(tester);
        expect(find.text(l10n.nearYouExplanationTitle), findsNothing);
        expect(_calls(FakeLocationPlatform.requestOp), 0);
        expect(_calls(FakeLocationPlatform.readOp), 0);
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(nearYouState(tester).selection, isA<NearYouNothing>());
      });

      testWidgets('"Allow" then the OS allows: the approximate point, rounded '
          'to 2 decimals, in memory only (R8)', (tester) async {
        final l10n = await start(tester);
        await _tapEntry(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        expect(_calls(FakeLocationPlatform.requestOp), 1);
        final selection = nearYouState(tester).selection;
        expect(selection, isA<NearYouPoint>());
        expect(
          (selection as NearYouPoint).location,
          ApproximateLocation.rounded(latitude: 43.24, longitude: 76.95),
        );
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(find.text(l10n.nearYouSettingsTitle), findsNothing);
      });

      testWidgets('"Allow", the OS denies (asks again later): the district '
          'picker opens, the choice is kept on the device (S6.2, AC11)', (
        tester,
      ) async {
        final l10n = await start(tester);
        _platform.dialogAnswer = DeviceLocationPermission.askable;
        await _tapEntry(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
        expect(find.text('Medeu'), findsOneWidget);
        expect(find.text('Bostandyk'), findsOneWidget);
        await tester.tap(find.text('Bostandyk'));
        await settleClient(tester);
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(
          nearYouState(tester).selection,
          const NearYouInDistrict('d-bostandyk'),
        );
        expect(
          await sl<LocalStorage>().read(key: 'near_you_district_id'),
          'd-bostandyk',
        );
      });

      testWidgets('closing the picker changes nothing', (tester) async {
        final l10n = await start(tester);
        _platform.dialogAnswer = DeviceLocationPermission.askable;
        await _tapEntry(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
        // The overlay is dismissed by its barrier.
        await tester.tapAt(const Offset(180, 20));
        await settleClient(tester);
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(nearYouState(tester).selection, isA<NearYouNothing>());
        expect(
          await sl<LocalStorage>().read(key: 'near_you_district_id'),
          isNull,
        );
      });

      testWidgets('denied permanently: the picker, then the banner "Open '
          'settings" with the district kept (S6.2, A17)', (tester) async {
        final l10n = await start(tester);
        _platform.permissionNow = DeviceLocationPermission.deniedForever;
        await _tapEntry(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
        await tester.tap(find.text('Medeu'));
        await settleClient(tester);
        expect(find.text(l10n.nearYouSettingsTitle), findsOneWidget);
        expect(find.text(l10n.nearYouSettingsMessage), findsOneWidget);
        expect(
          nearYouState(tester).selection,
          const NearYouInDistrict('d-medeu'),
        );
        // A later use needs no picker: the district is kept.
        await _tapEntry(tester);
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(find.text(l10n.nearYouSettingsTitle), findsOneWidget);
      });

      testWidgets('"Open settings" opens the settings of the app', (
        tester,
      ) async {
        final l10n = await start(tester);
        _platform.permissionNow = DeviceLocationPermission.deniedForever;
        await _tapEntry(tester);
        await tester.tap(find.text('Medeu'));
        await settleClient(tester);
        await tester.tap(find.text(l10n.nearYouSettingsOpen));
        await settleClient(tester);
        expect(_calls(FakeLocationPlatform.openSettingsOp), 1);
      });

      testWidgets('back from the settings with the permission on: the point '
          'is read silently, the banner goes', (tester) async {
        final l10n = await start(tester);
        _platform.permissionNow = DeviceLocationPermission.deniedForever;
        await _tapEntry(tester);
        await tester.tap(find.text('Medeu'));
        await settleClient(tester);
        expect(find.text(l10n.nearYouSettingsTitle), findsOneWidget);
        _platform.permissionNow = DeviceLocationPermission.granted;
        await returnToApp(tester);
        expect(find.text(l10n.nearYouSettingsTitle), findsNothing);
        expect(nearYouState(tester).selection, isA<NearYouPoint>());
        expect(find.text(l10n.nearYouExplanationTitle), findsNothing);
      });

      testWidgets('the permission is revoked while the app runs: the point '
          'is dropped, the district is used, no error', (tester) async {
        final l10n = await start(tester);
        _platform.permissionNow = DeviceLocationPermission.granted;
        await _tapEntry(tester);
        expect(nearYouState(tester).selection, isA<NearYouPoint>());
        _platform.permissionNow = DeviceLocationPermission.deniedForever;
        await returnToApp(tester);
        expect(nearYouState(tester).location, isNull);
        expect(find.text(l10n.districtPickerTitle), findsNothing);
        expect(find.byType(KezinStateView), findsNothing);
      });

      testWidgets('the location service is off: the picker opens', (
        tester,
      ) async {
        final l10n = await start(tester);
        _platform.permissionNow = DeviceLocationPermission.serviceOff;
        await _tapEntry(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
      });

      testWidgets('a position that cannot be read: the picker opens, no '
          'crash', (tester) async {
        final l10n = await start(tester);
        _platform
          ..permissionNow = DeviceLocationPermission.granted
          ..readFails = true;
        await _tapEntry(tester);
        expect(find.text(l10n.districtPickerTitle), findsOneWidget);
      });

      testWidgets('a second use, already explained and still askable: the OS '
          'dialog without the explanation', (tester) async {
        final l10n = await start(tester);
        _platform.dialogAnswer = DeviceLocationPermission.askable;
        await _tapEntry(tester);
        await tester.tap(find.text(l10n.nearYouExplanationAllow));
        await settleClient(tester);
        await tester.tapAt(const Offset(180, 20));
        await settleClient(tester);
        expect(_calls(FakeLocationPlatform.requestOp), 1);
        _platform.dialogAnswer = DeviceLocationPermission.granted;
        await _tapEntry(tester);
        expect(find.text(l10n.nearYouExplanationTitle), findsNothing);
        expect(_calls(FakeLocationPlatform.requestOp), 2);
        expect(nearYouState(tester).selection, isA<NearYouPoint>());
      });

      testWidgets('the banner is hidden while permission is not denied '
          'permanently', (tester) async {
        final l10n = await start(tester);
        expect(find.byType(NearYouSettingsBanner), findsOneWidget);
        expect(find.text(l10n.nearYouSettingsTitle), findsNothing);
      });
    });
  }

  group('the district picker states', () {
    Future<ClientFeedLocalizations> openPicker(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await pumpNearYou(tester, locale: locale);
      sl<FakeLocationPlatform>().permissionNow =
          DeviceLocationPermission.deniedForever;
      return feedL10n(locale);
    }

    testWidgets('while the districts load: a spinner with a label', (
      tester,
    ) async {
      final l10n = await openPicker(tester);
      FakeCallControl.instance.hold(FakeDistrictsRemoteDataSource.listOp);
      await _tapEntry(tester);
      expect(find.text(l10n.districtPickerTitle), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.districtPickerLoading), findsWidgets);
      FakeCallControl.instance.release(FakeDistrictsRemoteDataSource.listOp);
      await settleClient(tester);
      expect(find.text('Medeu'), findsOneWidget);
    });

    for (final locale in clientTestLocales) {
      testWidgets('districts are named in ${locale.languageCode}', (
        tester,
      ) async {
        await openPicker(tester, locale: locale);
        await _tapEntry(tester);
        final names =
            (sl<FakeDistrictsRemoteDataSource>()
                        .districtsByCity['city-almaty'] ??
                    const [])
                .map(
                  (d) => switch (locale.languageCode) {
                    'ru' => d.ru,
                    'kk' => d.kk,
                    _ => d.en,
                  },
                );
        for (final name in names) {
          expect(find.text(name), findsOneWidget);
        }
      });
    }

    testWidgets('a city with no districts: the empty state', (tester) async {
      final l10n = await openPicker(tester);
      sl<FakeDistrictsRemoteDataSource>().districtsByCity.clear();
      await _tapEntry(tester);
      expect(find.text(l10n.districtPickerEmptyTitle), findsOneWidget);
    });

    testWidgets('offline: the offline state with Retry; the selection is '
        'unchanged', (tester) async {
      final l10n = await openPicker(tester);
      FakeCallControl.instance.failNextOffline(
        FakeDistrictsRemoteDataSource.listOp,
      );
      await _tapEntry(tester);
      expect(find.text(l10n.districtPickerOfflineTitle), findsOneWidget);
      expect(nearYouState(tester).selection, isA<NearYouNothing>());
    });

    testWidgets('Retry loads on its button and shows the districts', (
      tester,
    ) async {
      final l10n = await openPicker(tester);
      FakeCallControl.instance.failNext(FakeDistrictsRemoteDataSource.listOp);
      await _tapEntry(tester);
      expect(find.text(l10n.districtPickerErrorTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: find.descendant(
          of: find.byType(KezinStateView),
          matching: find.byType(KezinButton),
        ),
        operation: FakeDistrictsRemoteDataSource.listOp,
      );
      expect(find.text('Medeu'), findsOneWidget);
    });

    testWidgets('a Retry that fails again keeps the error', (tester) async {
      final l10n = await openPicker(tester);
      FakeCallControl.instance.failNext(FakeDistrictsRemoteDataSource.listOp);
      await _tapEntry(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: find.descendant(
          of: find.byType(KezinStateView),
          matching: find.byType(KezinButton),
        ),
        operation: FakeDistrictsRemoteDataSource.listOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.districtPickerErrorTitle), findsOneWidget);
    });
  });

  // Skipped: the feed has no "near you" entry yet.
  testWidgets(
    'the feed offers "near you" and ranks by the chosen district or the '
    'approximate location (BRQ-03 S1.2, S6, AC11) [skip: not wired: '
    'FeedView has no NearYouBloc and the feed request has no district or '
    'near_lat/near_lng; needs a design for the entry and the contract '
    'parameters]',
    (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await pumpFeed(tester);
      expect(find.byType(NearYouSettingsBanner), findsOneWidget);
    },
    skip: true,
  );

  group('layout', () {
    testClientLayouts('the explanation sheet and the district picker', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: nearYouTestRoutes,
        path: nearYouTestPath,
      );
      await _tapEntry(tester);
      final l10n = await feedL10n(layout.locale);
      expect(find.text(l10n.nearYouExplanationTitle), findsOneWidget);
      sl<FakeLocationPlatform>().dialogAnswer =
          DeviceLocationPermission.askable;
      await tester.tap(find.text(l10n.nearYouExplanationAllow));
      await settleClient(tester);
      expect(find.text(l10n.districtPickerTitle), findsOneWidget);
    });
  });
}
