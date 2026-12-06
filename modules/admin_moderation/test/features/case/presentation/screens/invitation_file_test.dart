import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_invitation_file_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_invitation_file_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_invitation_file_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file/invitation_file_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_decision/invitation_file_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_templates/invitation_file_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/invitation_file_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockGet extends Mock implements GetInvitationFileUseCase {}

class _MockResolve extends Mock implements ResolveInvitationFileUseCase {}

class _MockTemplates extends Mock
    implements ListInvitationFileTemplatesUseCase {}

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

const _templates = [
  ReplyTemplate(
    id: 'template-action',
    title: 'Action taken',
    body: 'Report {case_number}: we took action.',
    outcome: CaseOutcome.actionTaken,
  ),
  ReplyTemplate(
    id: 'template-none',
    title: 'No violation found',
    body: 'Report {case_number}: no violation found.',
    outcome: CaseOutcome.noViolationFound,
  ),
];

void main() {
  late _MockGet getFile;
  late _MockResolve resolve;

  setUpAll(() {
    registerFallbackValue(const GetInvitationFileParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      ResolveInvitationFileParams(
        file: invitationFile(),
        decision: InvitationFileDecision.warning,
        ruleCode: 'R6',
        reason: 'x',
        days: null,
        templateId: 'x',
      ),
    );
  });

  setUp(() {
    getFile = _MockGet();
    resolve = _MockResolve();
  });

  Future<void> pump(
    WidgetTester tester,
    OpenedInvitationFile opened, {
    Either<Failure, OpenedInvitationFile>? result,
  }) async {
    when(
      () => getFile(any()),
    ).thenAnswer((_) async => result ?? Right(opened));
    final templates = _MockTemplates();
    when(() => templates(any()))
        .thenAnswer((_) async => const Right(_templates));
    tester.view.physicalSize = const Size(1500, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fileBloc = InvitationFileBloc(getFile, now: () => fixtureNow)
      ..add(const InvitationFileStartedEvent('file-1'));
    addTearDown(fileBloc.close);
    final decisionBloc = InvitationFileDecisionBloc(resolve);
    addTearDown(decisionBloc.close);
    final templatesBloc = InvitationFileTemplatesBloc(templates);
    addTearDown(templatesBloc.close);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: AdminPathOpener((_) {}),
        child: MaterialApp(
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
                BlocProvider.value(value: fileBloc),
                BlocProvider.value(value: decisionBloc),
                BlocProvider.value(value: templatesBloc),
              ],
              child: const InvitationFileView(),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  OpenedInvitationFile opened([InvitationFile? file, bool canAct = true]) =>
      OpenedInvitationFile(file: file ?? invitationFile(), canAct: canAct);

  Finder pageButton(String label) => find.widgetWithText(KezinButton, label);
  Finder dialog() => find.byType(KezinDialog<bool>);
  Finder dialogButton(String label) => find.descendant(
    of: dialog(),
    matching: find.widgetWithText(KezinButton, label),
  );
  Finder selects() => find.descendant(
    of: dialog(),
    matching: find.byType(KezinSelectField<String>),
  );

  Future<void> choose(WidgetTester tester, Finder field, String option) async {
    await tester.ensureVisible(field);
    await _settle(tester);
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    await tester.ensureVisible(find.text(option).last);
    await _settle(tester);
    await tester.tap(find.text(option).last);
    await _settle(tester);
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(pageButton('Decide file'));
    await _settle(tester);
  }

  Future<void> pick(WidgetTester tester, String decision) async {
    await tester.tap(
      find.descendant(of: dialog(), matching: find.text(decision)),
    );
    await _settle(tester);
  }

  Future<void> fillMeasure(WidgetTester tester) async {
    await choose(tester, selects().at(0), 'R6 · Harassment or stalking');
    await tester.enterText(
      find
          .descendant(
            of: find.descendant(
              of: dialog(),
              matching: find.byType(KezinTextArea),
            ),
            matching: find.byType(EditableText),
          )
          .first,
      'Unwanted invitations to strangers.',
    );
    await _settle(tester);
  }

  ResolveInvitationFileParams sent() =>
      verify(() => resolve(captureAny())).captured.single
          as ResolveInvitationFileParams;

  group('the file view', () {
    testWidgets('shows the sender, history, reports and decision', (
      tester,
    ) async {
      await pump(tester, opened());

      expect(find.text('Invitations of Marat'), findsOneWidget);
      expect(find.text('Open'), findsWidgets);
      expect(find.text('Invitations sent'), findsOneWidget);
      expect(find.text('58'), findsOneWidget);
      expect(find.text('Reported in the last 30 days'), findsOneWidget);
      expect(find.text('Reports in this file'), findsOneWidget);
      for (final number in const [
        'C-2026-0470',
        'C-2026-0471',
        'C-2026-0472',
      ]) {
        expect(find.text(number), findsOneWidget);
      }
      expect(find.text('Reporter 1'), findsOneWidget);
      expect(find.text('No earlier cooldowns.'), findsOneWidget);
      expect(find.text('No earlier restrictions.'), findsOneWidget);
      expect(pageButton('Decide file'), findsOneWidget);
    });

    testWidgets('an overdue file is marked in words', (tester) async {
      await pump(tester, opened(invitationFile(overdue: true)));

      expect(find.textContaining('Overdue'), findsWidgets);
    });

    testWidgets('the report table is named for screen readers', (tester) async {
      await pump(tester, opened());

      expect(
        find.bySemanticsLabel('Reports of the invitation file'),
        findsWidgets,
      );
    });

    testWidgets('Support reads the file with no decision control', (
      tester,
    ) async {
      await pump(tester, opened(null, false));

      expect(pageButton('Decide file'), findsNothing);
      expect(
        find.text('Your role can read this file but not decide it.'),
        findsOneWidget,
      );
    });

    testWidgets('a decided file offers no decision', (tester) async {
      await pump(
        tester,
        opened(
          invitationFile(
            status: InvitationFileStatus.replied,
            decision: InvitationFileDecision.warning,
          ),
        ),
      );

      expect(pageButton('Decide file'), findsNothing);
      expect(
        find.text('The file is decided. A new report opens a new file.'),
        findsOneWidget,
      );
      expect(find.text('Warning'), findsWidgets);
    });

    testWidgets('a 403 shows that the role cannot open it', (tester) async {
      await pump(
        tester,
        opened(),
        result: Left(_failure(403, 'FORBIDDEN')),
      );

      expect(find.text('Not available for your role'), findsOneWidget);
    });

    testWidgets('a missing file says so', (tester) async {
      await pump(
        tester,
        opened(),
        result: Left(_failure(404, 'ADMIN_REPORT_FILE_NOT_FOUND')),
      );

      expect(find.text('Invitation file not found'), findsOneWidget);
    });
  });

  group('the decision', () {
    setUp(() {
      when(() => resolve(any())).thenAnswer(
        (_) async => Right(
          invitationFile(
            status: InvitationFileStatus.replied,
            decision: InvitationFileDecision.warning,
          ),
        ),
      );
    });

    testWidgets('no violation sends only the template', (tester) async {
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'No violation');
      expect(selects(), findsOneWidget);
      await choose(tester, selects().at(0), 'No violation found');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      final params = sent();
      expect(params.decision, InvitationFileDecision.noViolation);
      expect(params.templateId, 'template-none');
      expect(
        find.text('The file is decided. A new report opens a new file.'),
        findsOneWidget,
      );
      expect(
        find.text('Invitation file decided. Every reporter was answered.'),
        findsOneWidget,
      );
    });

    testWidgets('a warning sends the rule, the reason and the template', (
      tester,
    ) async {
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'Warning');
      await fillMeasure(tester);
      await choose(tester, selects().at(1), 'Action taken');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      final params = sent();
      expect(params.decision, InvitationFileDecision.warning);
      expect(params.ruleCode, 'R6');
      expect(params.reason, 'Unwanted invitations to strangers.');
      expect(params.templateId, 'template-action');
      expect(params.days, isNull);
    });

    testWidgets('a cooldown sends its days, 7 to 30', (tester) async {
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'Invitation cooldown');
      await fillMeasure(tester);
      await choose(tester, selects().at(1), 'Action taken');
      final days = find.descendant(
        of: dialog(),
        matching: find.byType(KezinTextField),
      );
      await tester.enterText(
        find.descendant(of: days, matching: find.byType(EditableText)),
        '3',
      );
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(find.text('Enter a whole number from 7 to 30.'), findsOneWidget);
      verifyNever(() => resolve(any()));

      await tester.enterText(
        find.descendant(of: days, matching: find.byType(EditableText)),
        '14',
      );
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      final params = sent();
      expect(params.decision, InvitationFileDecision.invitationCooldown);
      expect(params.days, 14);
    });

    testWidgets('only templates that fit the decision are offered', (
      tester,
    ) async {
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'Warning');
      await fillMeasure(tester);
      await tester.tap(
        find.descendant(of: selects().at(1), matching: find.byType(Text)).last,
      );
      await _settle(tester);

      expect(find.text('Action taken'), findsWidgets);
      expect(find.text('No violation found'), findsNothing);
    });

    testWidgets('a measure without a rule is refused before any request', (
      tester,
    ) async {
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'Warning');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(find.text('Choose the rule the action cites.'), findsOneWidget);
      verifyNever(() => resolve(any()));
    });

    testWidgets('the active automatic cooldown is shown and only confirmed', (
      tester,
    ) async {
      await pump(tester, opened(invitationFile(cooldowns: [cooldown()])));

      expect(
        find.text('The automatic cooldown is already in effect'),
        findsOneWidget,
      );

      await openDialog(tester);
      await pick(tester, 'Invitation cooldown');
      expect(
        find.text(
          'The automatic cooldown stays as it is. No second action is written.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog(), matching: find.byType(KezinTextField)),
        findsNothing,
      );
      await fillMeasure(tester);
      await choose(tester, selects().at(1), 'Action taken');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      final params = sent();
      expect(params.decision, InvitationFileDecision.invitationCooldown);
      expect(params.days, isNull);
    });

    testWidgets('a file decided meanwhile closes the dialog and reloads', (
      tester,
    ) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_FILE_ALREADY_DECIDED')),
      );
      await pump(tester, opened());
      var calls = 0;
      when(() => getFile(any())).thenAnswer((_) async {
        calls++;
        return Right(
          opened(
            invitationFile(
              status: InvitationFileStatus.replied,
              decision: InvitationFileDecision.warning,
            ),
          ),
        );
      });
      await openDialog(tester);
      await pick(tester, 'Warning');
      await fillMeasure(tester);
      await choose(tester, selects().at(1), 'Action taken');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(dialog(), findsNothing);
      expect(calls, 1);
      expect(
        find.text('This file was already decided. It has been reloaded.'),
        findsOneWidget,
      );
      expect(pageButton('Decide file'), findsNothing);
    });

    testWidgets('another failure stays in the dialog with the input', (
      tester,
    ) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Left(_failure(500, 'INTERNAL')),
      );
      await pump(tester, opened());
      await openDialog(tester);
      await pick(tester, 'Warning');
      await fillMeasure(tester);
      await choose(tester, selects().at(1), 'Action taken');
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(dialog(), findsOneWidget);
      expect(find.text('The file was not decided'), findsOneWidget);
      expect(find.text('Unwanted invitations to strangers.'), findsOneWidget);
    });
  });
}
