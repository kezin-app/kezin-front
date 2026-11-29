import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/case_registration_repository.dart';
import 'package:admin_moderation/src/features/queue/domain/usecases/register_case_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockRepository extends Mock implements CaseRegistrationRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@kezin.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

const _text = 'The guest could not sign in and asks why.';

CaseRegistration _guest({
  String? email = '  guest@example.test  ',
  DateTime? receivedAt,
  ReportTargetType targetType = ReportTargetType.event,
  String? targetId = '  3f2504e0-4f89-11d3-9a0c-0305e82c3301  ',
  String? category = 'R3',
  String description = '  $_text  ',
}) => CaseRegistration(
  kind: CaseRegistrationKind.guestComplaint,
  reporterEmail: email,
  receivedAt: receivedAt ?? DateTime.now().subtract(const Duration(hours: 2)),
  targetType: targetType,
  targetId: targetId,
  categoryCode: category,
  description: description,
);

CaseRegistration _staffCase({
  ReportTargetType targetType = ReportTargetType.user,
  String? targetId = '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
}) => CaseRegistration(
  kind: CaseRegistrationKind.staffReport,
  reporterEmail: 'ignored@example.test',
  receivedAt: DateTime(2020),
  targetType: targetType,
  targetId: targetId,
  categoryCode: 'R2',
  description: _text,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late RegisterCaseUseCase useCase;

  final registered = RegisteredCase(
    caseId: 'case-1',
    caseNumber: 'C-2026-0600',
    dueAt: DateTime.utc(2026, 12, 19),
  );

  setUpAll(() => registerFallbackValue(_guest()));

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(() => repository.register(any()))
        .thenAnswer((_) async => Right(registered));
    useCase = RegisterCaseUseCase(repository, session);
  });

  CaseRegistration sent() =>
      verify(() => repository.register(captureAny())).captured.single
          as CaseRegistration;

  test('a guest complaint is sent trimmed with the receipt time', () async {
    final receivedAt = DateTime.now().subtract(const Duration(days: 3));

    final result = await useCase(_guest(receivedAt: receivedAt));

    expect(result, Right<Failure, RegisteredCase>(registered));
    final request = sent();
    expect(request.kind, CaseRegistrationKind.guestComplaint);
    expect(request.reporterEmail, 'guest@example.test');
    expect(request.receivedAt, receivedAt.toUtc());
    expect(request.targetId, '3f2504e0-4f89-11d3-9a0c-0305e82c3301');
    expect(request.description, _text);
  });

  test('a staff case is received now and has no reporter address', () async {
    final before = DateTime.now().toUtc();

    await useCase(_staffCase());

    final request = sent();
    expect(request.kind, CaseRegistrationKind.staffReport);
    expect(request.reporterEmail, isNull);
    expect(request.receivedAt?.isBefore(before), isFalse);
  });

  test('the platform has no target id', () async {
    await useCase(_guest(targetType: ReportTargetType.platform));

    expect(sent().targetId, isNull);
  });

  test('Support is forbidden and makes no request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(_guest());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => repository.register(any()));
  });

  test('nobody signed in is unauthorized', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(_guest());

    expect(result.isLeft(), isTrue);
    verifyNever(() => repository.register(any()));
  });

  test('what the server would refuse is refused before any request', () async {
    final cases = {
      'no address': _guest(email: null),
      'not an address': _guest(email: 'guest.example.test'),
      'received in the future': _guest(
        receivedAt: DateTime.now().add(const Duration(hours: 1)),
      ),
      'short description': _guest(description: 'too short'),
    };
    for (final entry in cases.entries) {
      expect(
        _code(await useCase(entry.value)),
        'VALIDATION_ERROR',
        reason: entry.key,
      );
    }
    expect(
      _code(await useCase(_guest(category: 'P3'))),
      'REPORT_CATEGORY_NOT_ALLOWED',
    );
    expect(
      _code(await useCase(_guest(category: 'R18'))),
      'REPORT_CATEGORY_NOT_ALLOWED',
    );
    expect(
      _code(await useCase(_guest(targetId: '  '))),
      'REPORT_TARGET_ID_REQUIRED',
    );
    verifyNever(() => repository.register(any()));
  });

  test('a failure of the server is returned as it is', () async {
    const failure = AdminApiFailure(
      source: 'test',
      statusCode: 404,
      errorCode: 'REPORT_TARGET_NOT_FOUND',
      details: FailureDetails(statusCode: 404),
    );
    when(() => repository.register(any()))
        .thenAnswer((_) async => const Left(failure));

    final result = await useCase(_guest());

    expect(_code(result), 'REPORT_TARGET_NOT_FOUND');
  });
}
