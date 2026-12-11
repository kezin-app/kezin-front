import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_calendar_days_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_parameters_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_calendar_day_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_parameter_use_case.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/calendar/calendar_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/parameters/parameters_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/calendar_day_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/parameter_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/server_config_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockRepository extends Mock implements ServerConfigRepository {}

void main() {
  late _MockRepository repository;
  late MockSession session;

  final pilot = ServerParameter(
    key: 'events.pilot_pre_review_enabled',
    type: ParameterType.boolean,
    boolValue: true,
    description: 'Pilot review',
    updatedAt: fixtureNow,
  );
  final places = ServerParameter(
    key: 'events.max_places_per_event',
    type: ParameterType.integer,
    intValue: 30,
    description: 'Max places',
    updatedAt: fixtureNow,
  );

  setUpAll(() {
    registerFallbackValue(
      const ParameterEdit(key: 'k', type: ParameterType.boolean, reason: 'r'),
    );
    registerFallbackValue(
      CalendarDayEdit(day: fixtureNow, isWorkingDay: true),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.listParameters(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => Right(
        ParameterPage(
          items: [pilot, places],
          page: 1,
          totalPages: 1,
          totalItems: 2,
        ),
      ),
    );
    when(
      () => repository.listCalendarDays(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => Right(
        CalendarPage(
          items: [
            CalendarDay(
              day: DateTime(2026, 12, 16),
              isWorkingDay: false,
              note: 'Independence Day',
              updatedAt: fixtureNow,
            ),
            CalendarDay(
              day: DateTime(2026, 12, 26),
              isWorkingDay: true,
              updatedAt: fixtureNow,
            ),
          ],
          page: 1,
          totalPages: 1,
          totalItems: 2,
        ),
      ),
    );
    when(() => repository.updateParameter(any()))
        .thenAnswer((_) async => Right(pilot));
    when(() => repository.updateCalendarDay(any())).thenAnswer(
      (_) async => Right(
        CalendarDay(
          day: DateTime(2026, 12, 31),
          isWorkingDay: false,
          updatedAt: fixtureNow,
        ),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    final parameters = ParametersBloc(
      ListParametersUseCase(repository, session),
    );
    final calendar = CalendarBloc(ListCalendarDaysUseCase(repository, session));
    final saveParameter = ParameterSaveBloc(
      UpdateParameterUseCase(repository, session),
    );
    final saveDay = CalendarDaySaveBloc(
      UpdateCalendarDayUseCase(repository, session),
    );
    for (final bloc in [parameters, calendar, saveParameter, saveDay]) {
      addTearDown(bloc.close);
    }
    await pumpCompliance(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: parameters),
          BlocProvider.value(value: calendar),
          BlocProvider.value(value: saveParameter),
          BlocProvider.value(value: saveDay),
        ],
        child: const ServerConfigView(),
      ),
    );
    parameters.add(const ParametersStartedEvent());
    calendar.add(const CalendarStartedEvent());
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists the parameters with their values and the review note', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('events.pilot_pre_review_enabled'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('Some events always stay in review'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Change'), findsNWidgets(2));
  });

  testWidgets('ending the pilot review asks for a reason first', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await settle(tester);
    await tester.tap(find.text('Enabled'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Save value'));
    await settle(tester);
    expect(
      find.text('Write a reason of 5 to 1000 characters.'),
      findsOneWidget,
    );
    verifyNever(() => repository.updateParameter(any()));
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Reason'),
      'Pilot is over',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save value'));
    await settle(tester);
    final sent =
        verify(() => repository.updateParameter(captureAny())).captured.single
            as ParameterEdit;
    expect(sent.key, 'events.pilot_pre_review_enabled');
    expect(sent.boolValue, isFalse);
    expect(sent.reason, 'Pilot is over');
    expect(find.text('Change events.pilot_pre_review_enabled'), findsNothing);
  });

  testWidgets('an integer parameter needs a whole number', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').last);
    await settle(tester);
    await tester.enterText(find.widgetWithText(KezinTextField, 'Value'), 'x');
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Reason'),
      'More room',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save value'));
    await settle(tester);
    expect(find.text('Enter a whole number.'), findsOneWidget);
    verifyNever(() => repository.updateParameter(any()));
  });

  testWidgets('a server refusal shows its message in the dialog', (
    tester,
  ) async {
    when(() => repository.updateParameter(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 't',
          statusCode: 404,
          errorCode: 'APP_CONFIG_KEY_UNKNOWN',
          details: FailureDetails(statusCode: 404),
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Reason'),
      'Pilot is over',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save value'));
    await settle(tester);
    expect(find.text('This parameter does not exist.'), findsOneWidget);
  });

  testWidgets(
    'the calendar lists the days and says deadlines are not recomputed',
    (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Working days'));
      await settle(tester);
      expect(find.text('Independence Day'), findsOneWidget);
      expect(find.text('Non-working day'), findsOneWidget);
      expect(find.text('Working day'), findsOneWidget);
      expect(find.text('A change applies from now on'), findsOneWidget);
      expect(
        find.textContaining('Deadlines already stored are not recomputed'),
        findsOneWidget,
      );
    },
  );

  testWidgets('an admin marks a day as non-working', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Working days'));
    await settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Mark a day'));
    await settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Save day'));
    await settle(tester);
    expect(find.text('Enter a date.'), findsOneWidget);
    verifyNever(() => repository.updateCalendarDay(any()));
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDateField),
        matching: find.byType(EditableText),
      ),
      '31.12.2026',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Save day'));
    await settle(tester);
    final sent =
        verify(() => repository.updateCalendarDay(captureAny())).captured.single
            as CalendarDayEdit;
    expect(sent.day, DateTime(2026, 12, 31));
    expect(sent.isWorkingDay, isFalse);
    verify(
      () => repository.listCalendarDays(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).called(2);
  });

  testWidgets('support reads both and sees no edit control', (tester) async {
    when(() => session.currentStaff)
        .thenReturn(staffOf(AdminStaffRole.support));
    await pump(tester);
    expect(find.widgetWithText(KezinButton, 'Change'), findsNothing);
    await tester.tap(find.text('Working days'));
    await settle(tester);
    expect(find.widgetWithText(KezinButton, 'Mark a day'), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Change'), findsNothing);
    expect(find.text('Independence Day'), findsOneWidget);
  });

  testWidgets('a 403 on both shows the not available state', (tester) async {
    const forbidden = Left<Failure, Never>(
      AdminApiFailure(
        source: 't',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
        details: FailureDetails(statusCode: 403),
      ),
    );
    when(
      () => repository.listParameters(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => forbidden);
    when(
      () => repository.listCalendarDays(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => forbidden);
    await pump(tester);
    expect(find.byType(KezinStateView), findsOneWidget);
  });
}
