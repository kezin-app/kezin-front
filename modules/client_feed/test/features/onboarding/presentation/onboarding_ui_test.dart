// The guest onboarding (BRQ-01 S1 steps 1-2, R2, AC12; spec 103-1): city and
// interests with "Skip", choices kept only on the device, no location
// dialog. The real screen through `clientFeedRoutes`, real bloc, use cases
// and the real guest store on in-memory storage, over the fake catalog.
import 'package:brand/brand_config.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_feed/src/common/config/constants/client_feed_navigation_paths.dart';
import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../support/feed_ui_harness.dart';

FakeCatalogRemoteDataSource get _catalog => sl<FakeCatalogRemoteDataSource>();

GuestChoicesStore get _store => sl<GuestChoicesStore>();

Future<GuestChoices> _stored() async =>
    (await _store.read()).getOrElse(GuestChoices.new);

Future<bool> _done() async =>
    (await _store.isOnboardingDone()).getOrElse(() => false);

Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(KezinButton),
);

/// Scrolls the form until [finder] is on screen (the form is a list: Skip
/// sits at its end, at the fold of a 360 x 800 phone).
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200);
  await tester.pump();
}

/// Pumps the onboarding through its real route.
Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) => pumpClientRoutes(
  tester,
  routes: clientFeedRoutes,
  path: ClientFeedNavigationPaths.onboarding,
  locale: locale,
  size: size,
  textScale: textScale,
);

void main() {
  group('what the guest sees (S1 steps 1-2)', () {
    for (final locale in clientTestLocales) {
      testWidgets(
        'city, interests, Continue and Skip, ${locale.languageCode}',
        (
          tester,
        ) async {
          final env = await ClientFakeEnvironment.create();
          addTearDown(env.dispose);
          await _pump(tester, locale: locale);
          final l10n = await feedL10n(locale);
          expect(
            find.text(l10n.onboardingTitle(BrandConfig.appName)),
            findsOneWidget,
          );
          expect(find.text(l10n.onboardingDescription), findsOneWidget);
          expect(find.byType(KezinSelectField<String>), findsOneWidget);
          expect(
            find.text(_name('city-almaty', locale)),
            findsWidgets,
            reason: 'Almaty, the default city, is selected',
          );
          expect(find.text(l10n.onboardingInterestsTitle), findsOneWidget);
          await _reveal(tester, find.text(l10n.onboardingSkip));
          expect(find.byType(KezinFilterChip), findsNWidgets(8));
          expect(find.text(l10n.onboardingContinue), findsOneWidget);
          expect(find.text(l10n.onboardingSkip), findsOneWidget);
          expect(env.apiRequestsWithoutFake, isEmpty);
        },
      );
    }

    testWidgets('no location permission or OS dialog is asked (AC12)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await _pump(tester);
      for (final op in [
        FakeLocationPlatform.permissionOp,
        FakeLocationPlatform.requestOp,
        FakeLocationPlatform.readOp,
      ]) {
        expect(FakeCallControl.instance.calls(op), 0, reason: op);
      }
    });

    testWidgets('with no interests in the catalog the section is hidden', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      _catalog.seededCategories.clear();
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.onboardingInterestsTitle), findsNothing);
      expect(find.byType(KezinFilterChip), findsNothing);
      expect(find.text(l10n.onboardingContinue), findsOneWidget);
    });

    testWidgets('earlier choices come back selected', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await _store.finish(
        const GuestChoices(
          cityId: 'city-astana',
          interestIds: ['cat-music'],
        ),
      );
      await _pump(tester);
      expect(find.text('Astana'), findsWidgets);
      final chip = tester.widget<KezinFilterChip>(
        find.widgetWithText(KezinFilterChip, 'Music'),
      );
      expect(chip.selected, isTrue);
    });
  });

  group('what the choices do', () {
    testWidgets('Continue stores the city and interests on the device only '
        'and marks it done', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await tester.tap(find.widgetWithText(KezinFilterChip, 'Music'));
      await tester.pump();
      await tester.tap(find.widgetWithText(KezinFilterChip, 'Sport'));
      await tester.pump();
      await tester.tap(find.text(l10n.onboardingContinue));
      await settleClient(tester);
      expect(
        await _stored(),
        const GuestChoices(
          cityId: 'city-almaty',
          interestIds: ['cat-music', 'cat-sport'],
        ),
      );
      expect(await _done(), isTrue);
      expect(
        env.apiRequestsWithoutFake,
        isEmpty,
        reason: 'R2: nothing is sent anywhere',
      );
    });

    testWidgets('another city is chosen in the picker above the content', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await tester.tap(find.byType(KezinSelectField<String>));
      await settleClient(tester);
      expect(find.text('Shymkent'), findsOneWidget, reason: 'the options');
      expect(
        find.byType(KezinSelectField<String>),
        findsOneWidget,
        reason: 'the form stays under the overlay',
      );
      await tester.tap(find.text('Astana').last);
      await settleClient(tester);
      await tester.tap(find.text(l10n.onboardingContinue));
      await settleClient(tester);
      expect((await _stored()).cityId, 'city-astana');
    });

    testWidgets('Skip stores nothing and marks it done (A1)', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await tester.tap(find.widgetWithText(KezinFilterChip, 'Music'));
      await tester.pump();
      await _reveal(tester, find.text(l10n.onboardingSkip));
      await tester.tap(find.text(l10n.onboardingSkip));
      await settleClient(tester);
      expect((await _stored()).isEmpty, isTrue);
      expect(await _done(), isTrue);
    });

    testWidgets('it is due until finished, then not again', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      final due = sl<ShouldShowOnboardingUseCase>();
      expect((await due(const NoParams())).getOrElse(() => false), isTrue);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await _reveal(tester, find.text(l10n.onboardingSkip));
      await tester.tap(find.text(l10n.onboardingSkip));
      await settleClient(tester);
      expect((await due(const NoParams())).getOrElse(() => true), isFalse);
    });
  });

  group('load failures (the catalog cannot be read)', () {
    Finder retry(WidgetTester tester) => find.descendant(
      of: find.byType(KezinAnswerPage),
      matching: find.byType(KezinButton),
    );

    testWidgets('offline: the offline state with Retry and Skip', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakeCatalogRemoteDataSource.citiesOp,
      );
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.onboardingOfflineTitle), findsOneWidget);
      expect(find.text(l10n.onboardingRetry), findsOneWidget);
      expect(find.text(l10n.onboardingSkip), findsOneWidget);
      expect(find.byType(KezinFilterChip), findsNothing);
    });

    testWidgets('Retry loads on its button and shows the form', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeCatalogRemoteDataSource.citiesOp);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      expect(find.text(l10n.onboardingErrorTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.onboardingRetry),
        operation: FakeCatalogRemoteDataSource.citiesOp,
      );
      expect(
        find.text(l10n.onboardingTitle(BrandConfig.appName)),
        findsOneWidget,
      );
    });

    testWidgets('a Retry that fails again keeps the error', (tester) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeCatalogRemoteDataSource.citiesOp);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: _button(l10n.onboardingRetry),
        operation: FakeCatalogRemoteDataSource.citiesOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.onboardingErrorTitle), findsOneWidget);
    });

    testWidgets('Skip works from the error state: nothing stored, done', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(FakeCatalogRemoteDataSource.citiesOp);
      await _pump(tester);
      final l10n = await feedL10n(const Locale('en'));
      await tester.tap(find.text(l10n.onboardingSkip));
      await settleClient(tester);
      expect((await _stored()).isEmpty, isTrue);
      expect(await _done(), isTrue);
      expect(retry(tester), findsWidgets, reason: 'the screen was the error');
    });
  });

  // The guest store is the real one on in-memory storage with a hold point
  // on `finish`, so the saving state can be looked at.
  for (final failure in [false, true]) {
    testWidgets(
      'Continue shows its loading state, taps are ignored'
      '${failure ? ', the save fails' : ''}',
      (tester) async {
        final env = await ClientFakeEnvironment.create();
        addTearDown(env.dispose);
        await _pump(tester);
        final l10n = await feedL10n(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: _button(l10n.onboardingContinue),
          operation: guestChoicesFinishOp,
          failWith: failure
              ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
              : null,
        );
      },
    );
  }

  testWidgets('the screen meets the accessibility guidelines', (tester) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    await _pump(tester);
    await expectAccessibilityGuidelines(tester);
  });

  group('layout', () {
    testClientLayouts('the onboarding with eight interests', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: clientFeedRoutes,
        path: ClientFeedNavigationPaths.onboarding,
      );
      // The form is a list: the chips and Skip are reached by scrolling.
      final l10n = await feedL10n(layout.locale);
      await _reveal(tester, find.text(l10n.onboardingSkip));
      expect(find.text(l10n.onboardingSkip), findsOneWidget);
    });
  });
}

/// The seeded name of a city in [locale].
String _name(String cityId, Locale locale) {
  final city = sl<FakeCatalogRemoteDataSource>().seededCities.firstWhere(
    (c) => c.id == cityId,
  );
  return switch (locale.languageCode) {
    'ru' => city.names.ru,
    'kk' => city.names.kk,
    _ => city.names.en,
  };
}
