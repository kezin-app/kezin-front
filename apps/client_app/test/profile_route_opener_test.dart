import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_app/src/common/presentation/screens/profile_wall_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = RegExp('verif|safe|checked', caseSensitive: false);

void main() {
  usePackageAssets();

  group('ProfileRouteContract opener (Story 102.2, D2)', () {
    late bool signedIn;
    late List<String> publicProfiles;
    late List<String> walls;

    ClientRouteRegistry build({bool withOpener = true}) {
      final registry = buildClientRouteRegistry(
        SignInRequest(),
        RegistrationRequest(),
        openPhoneVerification: () async => true,
        isSignedIn: withOpener ? () => signedIn : null,
        openPublicProfile: withOpener ? publicProfiles.add : null,
        openProfileWall: withOpener ? walls.add : null,
      );
      return registry;
    }

    setUp(() {
      signedIn = true;
      publicProfiles = [];
      walls = [];
    });

    test('a signed-in viewer opens the public profile', () {
      final registry = build();

      expect(registry.canOpen(const ProfileRouteContract('u-2')), isTrue);
      registry.open(const ProfileRouteContract('u-2'));

      expect(publicProfiles, ['u-2']);
      expect(walls, isEmpty);
    });

    test("the viewer's own id opens the same public view", () {
      build().open(const ProfileRouteContract('me'));

      expect(publicProfiles, ['me']);
    });

    test('a guest opens the registration wall, not the profile', () {
      signedIn = false;

      build().open(const ProfileRouteContract('u-2'));

      expect(walls, ['u-2']);
      expect(publicProfiles, isEmpty);
    });

    test('the decision is taken on every open, not once', () {
      final registry = build()..open(const ProfileRouteContract('a'));
      signedIn = false;
      registry.open(const ProfileRouteContract('b'));
      signedIn = true;
      registry.open(const ProfileRouteContract('c'));

      expect(publicProfiles, ['a', 'c']);
      expect(walls, ['b']);
    });

    test('without openers the contract has none (101.7 keeps the shell)', () {
      expect(
        build(withOpener: false).canOpen(const ProfileRouteContract('u-2')),
        isFalse,
      );
    });
  });

  group('ProfileWallScreen', () {
    late List<PendingIntent> saved;
    late SignInRequest signInRequest;
    late ClientRouteRegistry registry;

    setUp(() {
      saved = [];
      signInRequest = SignInRequest();
      registry = buildClientRouteRegistry(
        signInRequest,
        RegistrationRequest(),
        openPhoneVerification: () async => true,
        savePendingIntent: (intent) async => saved.add(intent),
      );
    });

    Future<void> pump(WidgetTester tester, {String locale = 'en'}) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: registry,
          child: MaterialApp(
            locale: Locale(locale),
            theme: KezinTheme.light(),
            localizationsDelegates:
                AppLocalizationConfig.appLocalizationsDelegates,
            supportedLocales: AppLocalizationConfig.supportedLocales,
            home: const ProfileWallScreen(userId: 'u-9'),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows the wall copy and no profile data', (tester) async {
      await pump(tester);

      expect(find.text('Register to open the profile'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);
      expect(find.text('Already have an account? Sign in'), findsOneWidget);
      expect(find.byType(KezinProfileHeader), findsNothing);
      expect(find.text('u-9'), findsNothing);
    });

    testWidgets('Register stores the profile as the pending destination', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Register'));
      await tester.pump();
      await tester.pump();

      expect(saved, [const PendingDestination.profile('u-9')]);
    });

    testWidgets('Sign in stores the same pending destination', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pump();
      await tester.pump();

      expect(saved, [const PendingDestination.profile('u-9')]);
    });

    for (final (locale, title) in [
      ('ru', 'Зарегистрируйтесь, чтобы открыть профиль'),
      ('kk', 'Профильді ашу үшін тіркеліңіз'),
    ]) {
      testWidgets('is translated in $locale', (tester) async {
        await pump(tester, locale: locale);

        expect(find.text(title), findsOneWidget);
      });
    }

    testWidgets('uses none of the forbidden words', (tester) async {
      await pump(tester);

      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data ?? '');
      for (final value in shown) {
        expect(value, isNot(contains(_forbidden)), reason: value);
      }
    });
  });
}
