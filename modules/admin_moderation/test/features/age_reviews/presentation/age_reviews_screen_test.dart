import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/decide_age_review_use_case.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/list_age_reviews_use_case.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_review_decision/age_review_decision_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_reviews/age_reviews_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/widgets/age_reviews_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/age_review_fixtures.dart';
import '../../../helpers/queue_fixtures.dart';
import '../../../helpers/queue_ui_harness.dart';

class _MockList extends Mock implements ListAgeReviewsUseCase {}

class _MockDecide extends Mock implements DecideAgeReviewUseCase {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockList list;
  late _MockDecide decide;

  setUpAll(() {
    registerFallbackValue(const ListAgeReviewsParams());
    registerFallbackValue(
      const AgeReviewDecisionRequest(
        reviewId: 'x',
        decision: AgeReviewDecision.allowed,
        note: 'x',
      ),
    );
  });

  setUp(() {
    list = _MockList();
    decide = _MockDecide();
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        ageReviewPage([
          ageReview(),
          ageReview(
            id: 'age-review-4',
            first: '2011-01-20',
            attempted: '2002-01-20',
            status: AgeReviewStatus.refused,
            decidedBy: 'Admin',
            note: 'Same phone number.',
          ),
        ]),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(2200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final reviews = AgeReviewsBloc(list, now: () => fixtureNow)
      ..add(const AgeReviewsStartedEvent());
    addTearDown(reviews.close);
    final decision = AgeReviewDecisionBloc(decide);
    addTearDown(decision.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminModerationLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminModerationLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: reviews),
              BlocProvider.value(value: decision),
            ],
            child: const AgeReviewsView(),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Finder noteField() => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.byType(EditableText),
  );

  Future<void> open(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(KezinButton, label).first);
    await _settle(tester);
  }

  AgeReviewDecisionRequest sent() =>
      verify(() => decide(captureAny())).captured.single
          as AgeReviewDecisionRequest;

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the dates, the status and the decision of a decided one', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Age reviews'), findsWidgets);
    expect(find.text('Mar 14, 1999'), findsOneWidget);
    expect(find.text('Mar 14, 2010'), findsOneWidget);
    expect(find.text('Jan 20, 2002'), findsOneWidget);
    expect(find.text('Open'), findsWidgets);
    expect(find.text('Refusal kept'), findsWidgets);
    expect(find.textContaining('Admin, '), findsOneWidget);
    expect(find.textContaining('Same phone number.'), findsOneWidget);
    // Only the open review is offered a decision.
    expect(find.text('Keep refusal'), findsOneWidget);
    expect(find.text('Allow registration'), findsOneWidget);
  });

  testWidgets('erased dates are shown as erased', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        ageReviewPage([
          ageReview(
            status: AgeReviewStatus.allowed,
            first: null,
            attempted: null,
            decidedBy: 'Admin',
            note: 'Documents match.',
          ),
        ]),
      ),
    );
    await pump(tester);

    expect(find.text('Erased'), findsNWidgets(2));
  });

  testWidgets('Keep refusal sends the decision with the note', (tester) async {
    when(() => decide(any())).thenAnswer(
      (_) async => Right(ageReview(status: AgeReviewStatus.refused)),
    );
    await pump(tester);

    await open(tester, 'Keep refusal');
    expect(find.text('Keep the refusal'), findsOneWidget);
    await tester.enterText(noteField(), 'Same phone and the same birthday.');
    await tester.tap(dialogButton('Keep refusal'));
    await _settle(tester);

    final request = sent();
    expect(request.decision, AgeReviewDecision.refused);
    expect(request.reviewId, 'age-review-1');
    expect(request.note, 'Same phone and the same birthday.');
    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text('Refusal kept.'), findsOneWidget);
    // The list is read again after the decision.
    verify(() => list(any())).called(2);
  });

  testWidgets('Allow registration sends the decision with the note', (
    tester,
  ) async {
    when(() => decide(any())).thenAnswer(
      (_) async => Right(ageReview(status: AgeReviewStatus.allowed)),
    );
    await pump(tester);

    await open(tester, 'Allow registration');
    expect(
      find.textContaining('the person may register again'),
      findsOneWidget,
    );
    await tester.enterText(noteField(), 'A typo in the first date.');
    await tester.tap(dialogButton('Allow registration'));
    await _settle(tester);

    final request = sent();
    expect(request.decision, AgeReviewDecision.allowed);
    expect(request.note, 'A typo in the first date.');
    expect(find.text('Registration allowed.'), findsOneWidget);
  });

  testWidgets('a note that is too short is refused with no request', (
    tester,
  ) async {
    await pump(tester);

    await open(tester, 'Allow registration');
    await tester.enterText(noteField(), 'no');
    await tester.tap(dialogButton('Allow registration'));
    await _settle(tester);

    verifyNever(() => decide(any()));
    expect(find.text('Write a note of 5 to 500 characters.'), findsOneWidget);
    expect(find.byType(KezinDialog<bool>), findsOneWidget);
  });

  testWidgets('cancel closes the dialog with no request', (tester) async {
    await pump(tester);

    await open(tester, 'Keep refusal');
    await tester.tap(dialogButton('Cancel'));
    await _settle(tester);

    verifyNever(() => decide(any()));
    expect(find.byType(KezinDialog<bool>), findsNothing);
  });

  testWidgets('a review decided meanwhile shows its message and reloads', (
    tester,
  ) async {
    when(() => decide(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_AGE_REVIEW_ALREADY_DECIDED')),
    );
    await pump(tester);

    await open(tester, 'Keep refusal');
    await tester.enterText(noteField(), 'Same phone and the same birthday.');
    await tester.tap(dialogButton('Keep refusal'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(
      find.text('This review was already decided. The list is reloaded.'),
      findsOneWidget,
    );
    verify(() => list(any())).called(2);
  });

  testWidgets('another failure stays in the dialog', (tester) async {
    when(() => decide(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);

    await open(tester, 'Keep refusal');
    await tester.enterText(noteField(), 'Same phone and the same birthday.');
    await tester.tap(dialogButton('Keep refusal'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    expect(find.text('The decision was not saved'), findsOneWidget);
  });

  testWidgets('Support reads the table and gets no decision buttons', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(ageReviewPage([ageReview()], canDecide: false)),
    );
    await pump(tester);

    expect(find.text('Mar 14, 1999'), findsOneWidget);
    expect(find.text('Keep refusal'), findsNothing);
    expect(find.text('Allow registration'), findsNothing);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text('Mar 14, 1999'), findsNothing);
  });

  testWidgets('a status filter reads the list narrowed to it', (tester) async {
    await pump(tester);

    await chooseFilter(tester, 'Status', 'Registration allowed');

    final params = verify(() => list(captureAny())).captured
        .cast<ListAgeReviewsParams>();
    expect(params.last.status, AgeReviewStatus.allowed);
    expect(params.last.page, 1);
  });

  testWidgets('an empty list and a failed list have their own states', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer((_) async => Right(ageReviewPage([])));
    await pump(tester);
    expect(find.text('No age reviews'), findsOneWidget);
  });

  testWidgets('a failed read offers a retry', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);
    expect(find.text('Age reviews did not load'), findsOneWidget);

    when(() => list(any())).thenAnswer(
      (_) async => Right(ageReviewPage([ageReview()])),
    );
    await tester.tap(find.text('Retry'));
    await _settle(tester);
    expect(find.text('Mar 14, 1999'), findsOneWidget);
  });
}
