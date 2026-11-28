import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_appeal_status.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reliability.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_reputation.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/own_profile_fixtures.dart';

class _MockUseCase extends Mock implements GetOwnProfileUseCase {}

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = {
  'en': RegExp('verif|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|проверк|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

void main() {
  usePackageAssets();

  late _MockUseCase useCase;
  late ClientRouteRegistry registry;
  late List<AppealRouteContract> appeals;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    useCase = _MockUseCase();
    registry = ClientRouteRegistry();
    appeals = [];
  });

  void answer(Either<Failure, OwnProfile> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<OwnProfileBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = OwnProfileBloc(useCase)..add(const OwnProfileEvent.started());
    // Closing inside the fake-async test zone is not awaited: it would hang.
    addTearDown(() => unawaited(bloc.close()));
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: registry,
        child: BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: Locale(locale),
            theme: KezinTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              ClientProfileLocalizations.delegate,
              SharedLocalizations.delegate,
            ],
            supportedLocales: ClientProfileLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(child: OwnProfileView()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return bloc;
  }

  Finder text(String value) => find.text(value);

  group('content', () {
    testWidgets('a new user: stats, no reputation, reliability as a dash', (
      tester,
    ) async {
      answer(Right(profile()));
      await pump(tester);

      expect(text('Aida Nur'), findsOneWidget);
      expect(text('Almaty · Less than a month on Kezin'), findsOneWidget);
      expect(text('Events created'), findsOneWidget);
      expect(text('Events attended'), findsOneWidget);
      expect(text('Attendance at your events'), findsNothing);
      expect(text('Cancellations in 90 days'), findsNothing);
      expect(text('Your reliability'), findsOneWidget);
      expect(text('—'), findsOneWidget);
      expect(
        text('Shown after 5 confirmations. Only you see this.'),
        findsOneWidget,
      );
      expect(text('Hiking'), findsOneWidget);
      expect(text('Chess'), findsOneWidget);
      expect(text('Russian'), findsOneWidget);
      expect(text('Kazakh'), findsOneWidget);
      expect(text('Commercial'), findsNothing);
      // No avatar: the initials of the name.
      expect(text('AN'), findsOneWidget);
    });

    testWidgets(
      'under 3 events: a dash with the note, no new-organizer label',
      (
        tester,
      ) async {
        answer(
          Right(
            profile(
              reputation: const OwnReputation(
                eventsHeld: 1,
                cancellations90d: 0,
                forceMajeureCancellations90d: 0,
              ),
            ),
          ),
        );
        await pump(tester);

        expect(text('Attendance at your events'), findsOneWidget);
        expect(text('Shown after 3 events with attendance'), findsOneWidget);
        expect(find.textContaining('New organizer'), findsNothing);
        // The rate and the reliability both show a dash.
        expect(text('—'), findsNWidgets(2));
      },
    );

    testWidgets('3 or more events: the rate and the cancellations', (
      tester,
    ) async {
      answer(
        Right(
          profile(
            months: 5,
            reputation: const OwnReputation(
              eventsHeld: 4,
              attendanceRatePercent: 80,
              cancellations90d: 1,
              forceMajeureCancellations90d: 2,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('80 %'), findsOneWidget);
      expect(text('Cancellations in 90 days'), findsOneWidget);
      expect(text('1'), findsOneWidget);
      expect(text('Force majeure: 2'), findsOneWidget);
      expect(text('Almaty · 5 months on Kezin'), findsOneWidget);
      expect(find.textContaining('Shown after 3 events'), findsNothing);
    });

    testWidgets('reliability with a value shows it and what it rests on', (
      tester,
    ) async {
      answer(
        Right(
          profile(
            reliability: const OwnReliability(
              percent: 90,
              confirmationsCounted: 10,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(text('90 %'), findsOneWidget);
      expect(
        text('Based on 10 confirmed events. Only you see this.'),
        findsOneWidget,
      );
    });

    testWidgets('a Commercial profile carries the label', (tester) async {
      answer(Right(profile(isCommercial: true)));
      await pump(tester);

      expect(text('Commercial'), findsOneWidget);
    });
  });

  group('restricted reliability', () {
    testWidgets(
      'shows the reason, the date and Appeal, which opens the appeal',
      (
        tester,
      ) async {
        registry.register<AppealRouteContract>(appeals.add);
        answer(Right(profile(reliability: restricted())));
        await pump(tester);

        expect(
          find.textContaining('Attendance 40 % is below 60 %.'),
          findsOneWidget,
        );
        expect(find.textContaining('Restriction since'), findsOneWidget);
        expect(text('40 %'), findsOneWidget);

        await tester.tap(text('Appeal'));
        await tester.pump();

        expect(appeals, [
          const AppealRouteContract(appealCaseId: 'decision-1'),
        ]);
      },
    );

    testWidgets('without an opener Appeal shows a message', (tester) async {
      answer(Right(profile(reliability: restricted())));
      await pump(tester);

      await tester.tap(text('Appeal'));
      await tester.pump();

      expect(text('Appeals will be available soon'), findsOneWidget);
      expect(appeals, isEmpty);
    });

    for (final (status, expected) in [
      (OwnAppealStatus.underReview, 'Your appeal is under review'),
      (OwnAppealStatus.upheld, 'Appeal upheld'),
      (OwnAppealStatus.rejected, 'Appeal rejected'),
    ]) {
      testWidgets('an appeal $status shows its status, not the action', (
        tester,
      ) async {
        answer(Right(profile(reliability: restricted(appeal: status))));
        await pump(tester);

        expect(find.textContaining(expected), findsOneWidget);
        expect(text('Appeal'), findsNothing);
      });
    }
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final pending = Completer<Either<Failure, OwnProfile>>();
      when(() => useCase(any())).thenAnswer((_) => pending.future);
      await pump(tester);

      expect(text('Loading your profile'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });

    testWidgets('offline offers Retry, which reloads', (tester) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);

      expect(text('No connection'), findsOneWidget);

      answer(Right(profile()));
      await tester.tap(text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(text('Aida Nur'), findsOneWidget);
      expect(text('No connection'), findsNothing);
    });

    testWidgets('an error offers Retry', (tester) async {
      answer(const Left(ServiceUnavailableFailure(source: 'test')));
      await pump(tester);

      expect(text('Could not load your profile'), findsOneWidget);
      expect(text('Try again'), findsOneWidget);
      expect(text('Aida Nur'), findsNothing);
    });
  });

  group('words never used about a person (R10)', () {
    for (final MapEntry(key: locale, value: pattern) in _forbidden.entries) {
      testWidgets('no forbidden word is shown in $locale', (tester) async {
        answer(
          Right(
            profile(
              isCommercial: true,
              months: 7,
              reputation: const OwnReputation(
                eventsHeld: 5,
                attendanceRatePercent: 75,
                cancellations90d: 2,
                forceMajeureCancellations90d: 1,
              ),
              reliability: restricted(appeal: OwnAppealStatus.underReview),
            ),
          ),
        );
        await pump(tester, locale: locale);

        final shown = tester
            .widgetList<Text>(find.byType(Text))
            .map(
              (widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '',
            )
            .where((value) => value.isNotEmpty)
            .toList();
        expect(shown, isNotEmpty);
        for (final value in shown) {
          expect(value, isNot(contains(pattern)), reason: value);
        }
      });
    }

    for (final MapEntry(key: locale, value: pattern) in _forbidden.entries) {
      test('the own-profile copy in $locale has no forbidden word', () {
        final arb = jsonDecode(
          File('lib/l10n/client_profile_$locale.arb').readAsStringSync(),
        ) as Map<String, dynamic>;
        final copy = {
          for (final entry in arb.entries)
            if (entry.key.startsWith('own') && entry.value is String)
              entry.key: entry.value as String,
        };
        expect(copy, isNotEmpty);
        copy.forEach((key, value) {
          expect(value, isNot(contains(pattern)), reason: key);
        });
      });
    }
  });
}
