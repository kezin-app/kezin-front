import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/screens/profile_wall_screen.dart';
import 'package:client_app/src/common/presentation/screens/request_wall_screen.dart';
import 'package:client_profile/client_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';
import 'support/path_navigation_harness.dart';

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = RegExp('verif|safe|checked', caseSensitive: false);

void main() {
  usePackageAssets();

  group('public profile path (Story 102.2, D2)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the public profile with the user id intact', () {
      final match = harness.match(ClientProfilePaths.publicProfileOf('u-2'));

      expect(match.name, PublicProfileRoute.name);
      expect(match.params.getString('userId'), 'u-2');
    });

    test(
      'a signed-in viewer opens the public profile and drops the wall',
      () async {
        harness.signedIn = true;

        final opened = await harness.navigate(
          ClientProfilePaths.publicProfileOf('u-2'),
        );

        expect(opened, isTrue);
        verifyNever(() => harness.stack.pushPath<Object?>(any()));
        final predicate =
            verify(() => harness.stack.removeWhere(captureAny()))
                    .captured
                    .single
                as RouteDataPredicate;
        final wall = MockRouteData();
        when(() => wall.name).thenReturn(ProfileWallRoute.name);
        final other = MockRouteData();
        when(() => other.name).thenReturn(PublicProfileRoute.name);
        expect(predicate(wall), isTrue);
        expect(predicate(other), isFalse);
      },
    );

    test("the viewer's own id opens the same public view", () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientProfilePaths.publicProfileOf('me'),
      );

      expect(opened, isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });

    test('a guest meets the registration wall, not the profile', () async {
      final opened = await harness.navigate(
        ClientProfilePaths.publicProfileOf('u-2'),
      );

      expect(opened, isFalse);
      verify(
        () => harness.stack.pushPath<Object?>(
          ClientAppPaths.profileWallOf('u-2'),
        ),
      ).called(1);
      verifyNever(() => harness.stack.removeWhere(any()));
    });

    test('the decision is taken on every open, not once', () async {
      harness.signedIn = true;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('a')),
        isTrue,
      );
      harness.signedIn = false;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('b')),
        isFalse,
      );
      harness.signedIn = true;
      expect(
        await harness.navigate(ClientProfilePaths.publicProfileOf('c')),
        isTrue,
      );

      verify(
        () =>
            harness.stack.pushPath<Object?>(ClientAppPaths.profileWallOf('b')),
      ).called(1);
      verifyNever(
        () =>
            harness.stack.pushPath<Object?>(ClientAppPaths.profileWallOf('a')),
      );
    });

    test('the wall path resolves with the user id intact', () {
      final match = harness.match(ClientAppPaths.profileWallOf('u-9'));

      expect(match.name, ProfileWallRoute.name);
      expect(match.params.getString('userId'), 'u-9');
    });
  });

  group('request path (BRQ-01 A18; Story 102.10)', () {
    late PathNavigationHarness harness;

    setUp(() => harness = PathNavigationHarness());

    test('resolves to the request with the id intact', () {
      final match = harness.match(ClientProfilePaths.requestDetailOf('r-1'));

      expect(match.name, RequestDetailRoute.name);
      expect(match.params.getString('requestId'), 'r-1');
    });

    test('a user opens the request and drops the wall', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(
        ClientProfilePaths.requestDetailOf('r-1'),
      );

      expect(opened, isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
      final predicate =
          verify(() => harness.stack.removeWhere(captureAny())).captured.single
              as RouteDataPredicate;
      final wall = MockRouteData();
      when(() => wall.name).thenReturn(RequestWallRoute.name);
      expect(predicate(wall), isTrue);
    });

    test('a guest meets the wall of the request', () async {
      final opened = await harness.navigate(
        ClientProfilePaths.requestDetailOf('r-2'),
      );

      expect(opened, isFalse);
      verify(
        () => harness.stack.pushPath<Object?>(
          ClientAppPaths.requestWallOf('r-2'),
        ),
      ).called(1);
    });

    test('the wall path resolves with the request id intact', () {
      final match = harness.match(ClientAppPaths.requestWallOf('r-2'));

      expect(match.name, RequestWallRoute.name);
      expect(match.params.getString('requestId'), 'r-2');
    });

    test('a signed-in user opens my requests and the data export', () async {
      harness.signedIn = true;
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
      ]) {
        expect(await harness.navigate(path), isTrue, reason: path);
      }
    });

    test('a guest is signed in first, resuming on the Profile tab '
        '(BRQ-01 R1, S11)', () async {
      for (final path in [
        ClientProfilePaths.myRequests,
        ClientProfilePaths.dataExport,
        ClientProfilePaths.deleteAccount,
      ]) {
        expect(await harness.navigate(path), isFalse, reason: path);
      }
      expect(
        harness.written,
        everyElement(
          const PendingDestination.tab(ClientMainTab.profile),
        ),
      );
      expect(harness.written, hasLength(3));
      expect(harness.signInRequest.requested.value, isTrue);
    });
  });

  group('registration walls', () {
    late MockStackRouter router;
    late MockPendingIntentWriter writer;

    setUp(() {
      registerFallbackValue(const PendingAction(type: 'fallback'));
      router = MockStackRouter();
      writer = MockPendingIntentWriter();
      when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
      when(() => writer.write(any())).thenAnswer((_) async {});
    });

    Future<void> pump(
      WidgetTester tester,
      Widget screen, {
      String locale = 'en',
    }) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepositoryProvider<PendingIntentWriter>.value(
          value: writer,
          child: MaterialApp(
            locale: Locale(locale),
            theme: KezinTheme.light(),
            localizationsDelegates:
                AppLocalizationConfig.appLocalizationsDelegates,
            supportedLocales: AppLocalizationConfig.supportedLocales,
            home: StackRouterScope(
              controller: router,
              stateHash: 0,
              child: screen,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    group('ProfileWallScreen', () {
      Future<void> pumpWall(WidgetTester tester, {String locale = 'en'}) =>
          pump(tester, const ProfileWallScreen(userId: 'u-9'), locale: locale);

      testWidgets('shows the wall copy and no profile data', (tester) async {
        await pumpWall(tester);

        expect(find.text('Register to open the profile'), findsOneWidget);
        expect(find.text('Register'), findsOneWidget);
        expect(find.text('Already have an account? Sign in'), findsOneWidget);
        expect(find.byType(KezinProfileHeader), findsNothing);
        expect(find.text('u-9'), findsNothing);
      });

      testWidgets(
        'Register stores the profile as the pending destination, then opens '
        'the registration',
        (tester) async {
          await pumpWall(tester);

          await tester.tap(find.text('Register'));
          await tester.pump();
          await tester.pump();

          verifyInOrder([
            () => writer.write(const PendingDestination.profile('u-9')),
            () => router.pushPath<Object?>(
              ClientAuthPaths.signInWith(mode: SignInMode.register.name),
            ),
          ]);
        },
      );

      testWidgets('Sign in stores the same pending destination', (
        tester,
      ) async {
        await pumpWall(tester);

        await tester.tap(find.text('Already have an account? Sign in'));
        await tester.pump();
        await tester.pump();

        verifyInOrder([
          () => writer.write(const PendingDestination.profile('u-9')),
          () => router.pushPath<Object?>(
            ClientAuthPaths.signInWith(mode: SignInMode.signIn.name),
          ),
        ]);
      });

      for (final (locale, title) in [
        ('ru', 'Зарегистрируйтесь, чтобы открыть профиль'),
        ('kk', 'Профильді ашу үшін тіркеліңіз'),
      ]) {
        testWidgets('is translated in $locale', (tester) async {
          await pumpWall(tester, locale: locale);

          expect(find.text(title), findsOneWidget);
        });
      }

      testWidgets('uses none of the forbidden words', (tester) async {
        await pumpWall(tester);

        final shown = tester
            .widgetList<Text>(find.byType(Text))
            .map((widget) => widget.data ?? '');
        for (final value in shown) {
          expect(value, isNot(contains(_forbidden)), reason: value);
        }
      });
    });

    group('RequestWallScreen', () {
      testWidgets('both actions store the request as the pending destination', (
        tester,
      ) async {
        await pump(tester, const RequestWallScreen(requestId: 'r-4'));

        await tester.tap(find.text('Register'));
        await tester.pump();
        await tester.pump();
        await tester.tap(find.text('Already have an account? Sign in'));
        await tester.pump();
        await tester.pump();

        verifyInOrder([
          () => writer.write(const PendingDestination.request('r-4')),
          () => router.pushPath<Object?>(
            ClientAuthPaths.signInWith(mode: SignInMode.register.name),
          ),
          () => writer.write(const PendingDestination.request('r-4')),
          () => router.pushPath<Object?>(
            ClientAuthPaths.signInWith(mode: SignInMode.signIn.name),
          ),
        ]);
      });
    });
  });
}
