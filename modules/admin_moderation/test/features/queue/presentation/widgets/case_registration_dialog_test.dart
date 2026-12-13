import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/domain/usecases/register_case_use_case.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/case_registration_dialog.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRegister extends Mock implements RegisterCaseUseCase {}

const _targetId = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';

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
  late _MockRegister register;
  RegisteredCase? result;
  final registered = RegisteredCase(
    caseId: 'case-1',
    caseNumber: 'C-2026-0600',
    dueAt: DateTime.utc(2026, 12, 19),
  );

  setUpAll(
    () => registerFallbackValue(
      const CaseRegistration(
        kind: CaseRegistrationKind.staffReport,
        targetType: ReportTargetType.platform,
        categoryCode: 'R1',
        description: 'x',
      ),
    ),
  );

  setUp(() async {
    register = _MockRegister();
    result = null;
    when(() => register(any())).thenAnswer((_) async => Right(registered));
    await sl.reset();
    sl.registerFactory<CaseRegistrationBloc>(
      () => CaseRegistrationBloc(register),
    );
  });

  tearDown(sl.reset);

  Future<void> open(WidgetTester tester, {String language = 'en'}) async {
    tester.view.physicalSize = const Size(1500, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: Locale(language),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminModerationLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminModerationLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await CaseRegistrationDialog.show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await _settle(tester);
  }

  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(KezinTextField),
    ),
    matching: find.byType(EditableText),
  );

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<RegisteredCase>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Future<void> openCategories(WidgetTester tester) async {
    await tester.tap(
      find
          .descendant(
            of: find.byType(KezinSelectField<String>),
            matching: find.byType(Text),
          )
          .last,
    );
    await _settle(tester);
  }

  Future<void> chooseCategory(WidgetTester tester, String option) async {
    await openCategories(tester);
    await tester.ensureVisible(find.textContaining(option).last);
    await _settle(tester);
    await tester.tap(find.textContaining(option).last);
    await _settle(tester);
  }

  Future<void> enter(WidgetTester tester, Finder target, String text) async {
    await tester.ensureVisible(target);
    await tester.enterText(target, text);
    await _settle(tester);
  }

  Future<void> fillCommon(WidgetTester tester) async {
    await enter(tester, field('Target ID'), '  $_targetId ');
    await chooseCategory(tester, 'R3');
    await enter(
      tester,
      find.descendant(
        of: find.byType(KezinTextArea),
        matching: find.byType(EditableText),
      ),
      'The guest could not sign in and asks why.',
    );
  }

  testWidgets('a guest complaint is sent with the address and receipt time', (
    tester,
  ) async {
    await open(tester);
    await enter(tester, field("Guest's e-mail address"), 'guest@example.test');
    await fillCommon(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    final sent =
        verify(() => register(captureAny())).captured.single
            as CaseRegistration;
    expect(sent.kind, CaseRegistrationKind.guestComplaint);
    expect(sent.reporterEmail, 'guest@example.test');
    expect(sent.receivedAt, isNotNull);
    expect(sent.receivedAt?.isUtc, isTrue);
    expect(sent.targetType, ReportTargetType.event);
    expect(sent.targetId?.trim(), _targetId);
    expect(sent.categoryCode, 'R3');
    expect(find.byType(KezinDialog<RegisteredCase>), findsNothing);
    expect(result, registered);
  });

  testWidgets('a staff case has no address and no receipt time', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Found by staff'));
    await _settle(tester);

    expect(find.text("Guest's e-mail address"), findsNothing);
    expect(find.text('Date received'), findsNothing);
    expect(
      find.text(
        'The case is received now and has no reporter, so no reply is sent.',
      ),
      findsOneWidget,
    );

    await fillCommon(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    final sent =
        verify(() => register(captureAny())).captured.single
            as CaseRegistration;
    expect(sent.kind, CaseRegistrationKind.staffReport);
    expect(sent.reporterEmail, isNull);
    expect(sent.receivedAt, isNull);
  });

  testWidgets('an empty form is refused on its fields, with no request', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    verifyNever(() => register(any()));
    expect(find.text('Enter a valid e-mail address.'), findsOneWidget);
    expect(find.text('Enter the ID of the target (a UUID).'), findsOneWidget);
    expect(find.text('Choose a category.'), findsOneWidget);
    expect(find.text('Write 20 to 1000 characters.'), findsOneWidget);
    expect(find.byType(KezinDialog<RegisteredCase>), findsOneWidget);
  });

  testWidgets('REPORT_TARGET_NOT_FOUND shows on the target field', (
    tester,
  ) async {
    when(() => register(any())).thenAnswer(
      (_) async => Left(_failure(404, 'REPORT_TARGET_NOT_FOUND')),
    );
    await open(tester);
    await tester.tap(find.text('Found by staff'));
    await _settle(tester);
    await fillCommon(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    expect(find.text('This target was not found.'), findsOneWidget);
    expect(find.byType(KezinDialog<RegisteredCase>), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('REPORT_CATEGORY_NOT_ALLOWED shows on the category field', (
    tester,
  ) async {
    when(() => register(any())).thenAnswer(
      (_) async => Left(_failure(422, 'REPORT_CATEGORY_NOT_ALLOWED')),
    );
    await open(tester);
    await tester.tap(find.text('Found by staff'));
    await _settle(tester);
    await fillCommon(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    expect(
      find.text('This category cannot be used for this case.'),
      findsOneWidget,
    );
  });

  testWidgets('another failure is a banner and keeps the input', (
    tester,
  ) async {
    when(() => register(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await open(tester);
    await tester.tap(find.text('Found by staff'));
    await _settle(tester);
    await fillCommon(tester);
    await tester.tap(dialogButton('Register'));
    await _settle(tester);

    expect(find.text('The case was not registered'), findsOneWidget);
    expect(find.text('Try again in a moment.'), findsOneWidget);
    expect(
      find.text('The guest could not sign in and asks why.'),
      findsOneWidget,
    );
  });

  for (final (language, other) in const [
    ('en', 'R16 · Other'),
    ('ru', 'R16 · Другое'),
    ('kk', 'R16 · Басқа'),
  ]) {
    testWidgets('each category shows its code once in $language', (
      tester,
    ) async {
      await open(tester, language: language);
      await openCategories(tester);

      expect(find.text(other), findsOneWidget);
      expect(find.textContaining(RegExp(r'R\d+ · R\d+')), findsNothing);
    });
  }
}
