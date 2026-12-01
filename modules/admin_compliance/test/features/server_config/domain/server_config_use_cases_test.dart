import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_calendar_days_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_parameters_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_calendar_day_use_case.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_parameter_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements ServerConfigRepository {}

final _parameter = ServerParameter(
  key: 'events.pilot_pre_review_enabled',
  type: ParameterType.boolean,
  boolValue: true,
  description: 'd',
  updatedAt: fixtureNow,
);

void main() {
  late _MockRepository repository;
  late MockSession session;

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
          items: [_parameter],
          page: 1,
          totalPages: 1,
          totalItems: 1,
        ),
      ),
    );
    when(
      () => repository.listCalendarDays(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const Right(
        CalendarPage(items: [], page: 1, totalPages: 1, totalItems: 0),
      ),
    );
    when(() => repository.updateParameter(any()))
        .thenAnswer((_) async => Right(_parameter));
    when(() => repository.updateCalendarDay(any())).thenAnswer(
      (_) async => Right(
        CalendarDay(day: fixtureNow, isWorkingDay: true, updatedAt: fixtureNow),
      ),
    );
  });

  String? code(Either<Failure, Object?> result) =>
      (result.swap().toOption().toNullable() as AdminApiFailure?)?.errorCode;

  test('every role reads; only admin and super admin may write', () async {
    for (final role in AdminStaffRole.values) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      final writes =
          role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin;
      final parameters = await ListParametersUseCase(repository, session)(1);
      final days = await ListCalendarDaysUseCase(repository, session)(1);
      expect(parameters.toOption().toNullable()?.canWrite, writes);
      expect(days.toOption().toNullable()?.canWrite, writes);
    }
  });

  group('UpdateParameterUseCase', () {
    UpdateParameterUseCase useCase() =>
        UpdateParameterUseCase(repository, session);

    ParameterEdit edit({
      ParameterType type = ParameterType.boolean,
      bool? flag = false,
      int? number,
      String reason = 'Pilot review ended',
    }) => ParameterEdit(
      key: 'events.pilot_pre_review_enabled',
      type: type,
      boolValue: flag,
      intValue: number,
      reason: reason,
    );

    test('saves a boolean value with its reason, trimmed', () async {
      expect(
        (await useCase()(edit(reason: '  Pilot over  '))).isRight(),
        isTrue,
      );
      final sent =
          verify(() => repository.updateParameter(captureAny())).captured.single
              as ParameterEdit;
      expect(sent.boolValue, isFalse);
      expect(sent.reason, 'Pilot over');
    });

    test(
      'a value of the wrong type is a mismatch, before any request',
      () async {
        expect(
          code(await useCase()(edit(flag: null, number: 3))),
          'APP_CONFIG_VALUE_TYPE_MISMATCH',
        );
        expect(
          code(await useCase()(edit(type: ParameterType.integer))),
          'APP_CONFIG_VALUE_TYPE_MISMATCH',
        );
        verifyNever(() => repository.updateParameter(any()));
      },
    );

    test('a reason outside 5 to 1000 characters is refused', () async {
      for (final reason in ['abcd', '    ', 'x' * 1001]) {
        expect(code(await useCase()(edit(reason: reason))), 'VALIDATION_ERROR');
      }
    });

    test('moderator and support make no request', () async {
      for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        expect(code(await useCase()(edit())), 'FORBIDDEN');
      }
      verifyNever(() => repository.updateParameter(any()));
    });
  });

  group('UpdateCalendarDayUseCase', () {
    UpdateCalendarDayUseCase useCase() =>
        UpdateCalendarDayUseCase(repository, session);

    test('saves the day without a time and drops an empty note', () async {
      await useCase()(
        CalendarDayEdit(
          day: DateTime(2026, 12, 16, 15, 30),
          isWorkingDay: false,
          note: '  ',
        ),
      );
      final sent =
          verify(() => repository.updateCalendarDay(captureAny()))
                  .captured
                  .single
              as CalendarDayEdit;
      expect(sent.day, DateTime(2026, 12, 16));
      expect(sent.note, isNull);
    });

    test(
      'a note over 200 characters is refused; support is forbidden',
      () async {
        expect(
          code(
            await useCase()(
              CalendarDayEdit(
                day: fixtureNow,
                isWorkingDay: true,
                note: 'x' * 201,
              ),
            ),
          ),
          'VALIDATION_ERROR',
        );
        when(() => session.currentStaff)
            .thenReturn(staffOf(AdminStaffRole.support));
        expect(
          code(
            await useCase()(
              CalendarDayEdit(day: fixtureNow, isWorkingDay: true),
            ),
          ),
          'FORBIDDEN',
        );
        verifyNever(() => repository.updateCalendarDay(any()));
      },
    );
  });
}
