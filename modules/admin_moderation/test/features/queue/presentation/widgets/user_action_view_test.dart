import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/register_case_use_case.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/user_action_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRegister extends Mock implements RegisterCaseUseCase {}

void main() {
  late _MockRegister register;
  final opened = <String>[];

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

  setUp(() {
    register = _MockRegister();
    opened.clear();
  });

  Future<void> pump(WidgetTester tester) async {
    final bloc = CaseRegistrationBloc(register);
    addTearDown(bloc.close);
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
          body: BlocProvider.value(
            value: bloc,
            child: UserActionView(userId: 'user-1', onOpened: opened.add),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('registers a staff case on the user and opens it', (
    tester,
  ) async {
    when(() => register(any())).thenAnswer(
      (_) async => Right(
        RegisteredCase(
          caseId: 'case-9',
          caseNumber: 'C-1',
          dueAt: DateTime.utc(2026, 12, 20),
        ),
      ),
    );
    await pump(tester);
    final registration =
        verify(() => register(captureAny())).captured.single
            as CaseRegistration;
    expect(registration.kind, CaseRegistrationKind.staffReport);
    expect(registration.targetType, ReportTargetType.user);
    expect(registration.targetId, 'user-1');
    expect(registration.categoryCode, 'R16');
    expect(registration.description.length, greaterThanOrEqualTo(20));
    expect(opened, ['case-9']);
  });

  testWidgets('a failure is shown, nothing opens and it can be retried', (
    tester,
  ) async {
    when(() => register(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 't',
          statusCode: 500,
          errorCode: 'INTERNAL',
          details: FailureDetails(statusCode: 500),
        ),
      ),
    );
    await pump(tester);
    expect(find.text('The case was not registered'), findsOneWidget);
    expect(opened, isEmpty);
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 100));
    verify(() => register(any())).called(2);
    expect(opened, isEmpty);
  });
}
