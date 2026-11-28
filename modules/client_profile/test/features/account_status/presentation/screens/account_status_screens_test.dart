import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_restricted_screen.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

void main() {
  late CoreNavigationBloc navigation;
  late ClientRouteRegistry registry;
  late List<AppealRouteContract> appeals;

  setUp(() {
    navigation = CoreNavigationBloc();
    registry = ClientRouteRegistry();
    appeals = [];
  });

  tearDown(() => navigation.close());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [RepositoryProvider.value(value: registry)],
        child: BlocProvider.value(
          value: navigation,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientProfileLocalizations.delegate,
            ],
            supportedLocales: ClientProfileLocalizations.supportedLocales,
            home: screen,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('AccountRestrictedScreen', () {
    testWidgets('a suspension shows the reason, the end date, Appeal and '
        'Sign out (matrix: Suspended)', (tester) async {
      await pump(
        tester,
        AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            reason: 'Repeated no-shows',
            blockedUntil: DateTime(2026, 12, 12, 12),
            appealCaseId: 'case-1',
          ),
        ),
      );

      expect(find.text('Your account is suspended'), findsOneWidget);
      expect(find.text('Repeated no-shows'), findsOneWidget);
      expect(find.text('Suspended until December 12'), findsOneWidget);
      expect(find.text('Appeal'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('a ban has no end date (matrix: Banned)', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.banned,
            reason: 'Fraud',
            appealCaseId: 'case-2',
          ),
        ),
      );

      expect(find.text('Your account is banned'), findsOneWidget);
      expect(find.text('Fraud'), findsOneWidget);
      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Appeal'), findsOneWidget);
    });

    testWidgets('without details: the generic reason, Sign out only '
        '(matrix: restricted at start)', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(status: UserStatus.suspended),
        ),
      );

      expect(find.text('A moderator restricted your account.'), findsOneWidget);
      expect(find.textContaining('until'), findsNothing);
      expect(find.text('Appeal'), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
      expect(find.byType(KezinButton), findsOneWidget);
    });

    testWidgets('Appeal opens the contract with the case id', (tester) async {
      registry.register<AppealRouteContract>(appeals.add);
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.banned,
            appealCaseId: 'case-2',
          ),
        ),
      );

      await tester.tap(find.text('Appeal'));
      await tester.pump();

      expect(appeals, [const AppealRouteContract(appealCaseId: 'case-2')]);
    });

    testWidgets('Appeal without an opener shows a Snackbar, no crash', (
      tester,
    ) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.banned,
            appealCaseId: 'case-2',
          ),
        ),
      );

      await tester.tap(find.text('Appeal'));
      await tester.pump();

      expect(find.text('Appeals will be available soon'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Sign out dispatches the logout', (tester) async {
      await pump(
        tester,
        const AccountRestrictedScreen(
          restriction: AccountRestriction(
            status: UserStatus.suspended,
            appealCaseId: 'case-1',
          ),
        ),
      );

      await tester.tap(find.text('Sign out'));
      await tester.pump();

      expect(navigation.state.nextCommand, isA<LoggedOutNavigationCommand>());
    });
  });

  group('AccountDeletionScreen', () {
    testWidgets('a pending deletion shows the date and Sign out', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27)),
      );

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(find.text('It will be deleted on December 27.'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pump();

      expect(navigation.state.nextCommand, isA<LoggedOutNavigationCommand>());
    });

    testWidgets('a pending deletion without a date shows no date', (
      tester,
    ) async {
      await pump(tester, const AccountDeletionScreen());

      expect(find.text('Account deletion is pending'), findsOneWidget);
      expect(find.textContaining('will be deleted'), findsNothing);
    });

    testWidgets('a deleted account shows no date (matrix: Deleted status)', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(isDeleted: true, dueOn: DateTime(2026, 12, 27)),
      );

      expect(find.text('Your account has been deleted'), findsOneWidget);
      expect(find.textContaining('December'), findsNothing);
    });

    testWidgets('a refused sign-in offers Back to the app and no sign out', (
      tester,
    ) async {
      await pump(
        tester,
        AccountDeletionScreen(dueOn: DateTime(2026, 12, 27), signedIn: false),
      );

      expect(find.text('Back to the app'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
      expect(find.text('It will be deleted on December 27.'), findsOneWidget);
    });
  });
}
