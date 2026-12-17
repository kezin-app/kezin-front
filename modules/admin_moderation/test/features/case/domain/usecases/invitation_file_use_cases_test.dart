import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/invitation_file_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_invitation_file_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/resolve_invitation_file_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/invitation_file_fixtures.dart';

class _MockFiles extends Mock implements InvitationFileRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

ResolveInvitationFileParams _params({
  InvitationFile? file,
  InvitationFileDecision decision = InvitationFileDecision.invitationCooldown,
  String? rule = 'R11',
  String reason = '  Unwanted invitations.  ',
  int? days = 14,
  String? template = 'template-1',
}) => ResolveInvitationFileParams(
  file: file ?? invitationFile(),
  decision: decision,
  ruleCode: rule,
  reason: reason,
  days: days,
  templateId: template,
);

void main() {
  late _MockFiles files;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(
      const InvitationFileResolution(
        groupId: 'x',
        decision: InvitationFileDecision.warning,
        templateId: 'x',
      ),
    );
  });

  setUp(() {
    files = _MockFiles();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => files.resolve(any()),
    ).thenAnswer((_) async => Right(invitationFile()));
  });

  InvitationFileResolution sent() =>
      verify(() => files.resolve(captureAny())).captured.single
          as InvitationFileResolution;

  group('GetInvitationFileUseCase', () {
    test('Support may read but not act', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      when(
        () => files.getFile('file-1'),
      ).thenAnswer((_) async => Right(invitationFile()));

      final result = await GetInvitationFileUseCase(files, session)(
        const GetInvitationFileParams('file-1'),
      );

      expect(result.fold((_) => null, (o) => o.canAct), isFalse);
    });

    test('a moderator may act', () async {
      when(
        () => files.getFile('file-1'),
      ).thenAnswer((_) async => Right(invitationFile()));

      final result = await GetInvitationFileUseCase(files, session)(
        const GetInvitationFileParams('file-1'),
      );

      expect(result.fold((_) => null, (o) => o.canAct), isTrue);
    });
  });

  group('ResolveInvitationFileUseCase', () {
    late ResolveInvitationFileUseCase useCase;

    setUp(() => useCase = ResolveInvitationFileUseCase(files, session));

    test(
      'a cooldown sends the rule, trimmed reason, days and template',
      () async {
        final result = await useCase(_params());

        expect(result.isRight(), isTrue);
        final request = sent();
        expect(request.decision, InvitationFileDecision.invitationCooldown);
        expect(request.ruleCode, 'R11');
        expect(request.reason, 'Unwanted invitations.');
        expect(request.cooldownDays, 14);
        expect(request.templateId, 'template-1');
      },
    );

    test('no violation sends no rule, reason or days', () async {
      await useCase(
        _params(decision: InvitationFileDecision.noViolation),
      );

      final request = sent();
      expect(request.ruleCode, isNull);
      expect(request.reason, isNull);
      expect(request.cooldownDays, isNull);
    });

    test('a warning sends no days', () async {
      await useCase(_params(decision: InvitationFileDecision.warning));

      expect(sent().cooldownDays, isNull);
    });

    test(
      'with the automatic cooldown active, the cooldown sends no days',
      () async {
        final file = invitationFile(cooldowns: [cooldown()]);

        await useCase(_params(file: file, days: null));

        expect(sent().cooldownDays, isNull);
      },
    );

    test(
      'an ended or moderator cooldown does not count as automatic',
      () async {
        final file = invitationFile(
          cooldowns: [
            cooldown(active: false),
            cooldown(id: 'c2', source: SenderCooldownSource.moderator),
          ],
        );

        final result = await useCase(_params(file: file, days: null));

        expect(_code(result), 'ADMIN_REPORT_DURATION_INVALID');
        verifyNever(() => files.resolve(any()));
      },
    );

    test('Support is forbidden with no request', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));

      final result = await useCase(_params());

      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => files.resolve(any()));
    });

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);

      final result = await useCase(_params());

      expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
      verifyNever(() => files.resolve(any()));
    });

    test('a decided file is refused before any request', () async {
      final result = await useCase(
        _params(file: invitationFile(status: InvitationFileStatus.replied)),
      );

      expect(_code(result), 'ADMIN_REPORT_FILE_ALREADY_DECIDED');
      verifyNever(() => files.resolve(any()));
    });

    test(
      'a missing rule, bad days and a missing template are refused',
      () async {
        expect(
          _code(await useCase(_params(rule: null))),
          'ADMIN_REPORT_RULE_REQUIRED',
        );
        expect(
          _code(await useCase(_params(reason: ' '))),
          'ADMIN_REPORT_RULE_REQUIRED',
        );
        expect(
          _code(await useCase(_params(days: 5))),
          'ADMIN_REPORT_DURATION_INVALID',
        );
        expect(
          _code(await useCase(_params(template: null))),
          'ADMIN_REPORT_TEMPLATE_NOT_FOUND',
        );
        verifyNever(() => files.resolve(any()));
      },
    );

    test('the server failure comes back as it is', () async {
      when(() => files.resolve(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ADMIN_REPORT_FILE_ALREADY_DECIDED',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );

      final result = await useCase(_params());

      expect(_code(result), 'ADMIN_REPORT_FILE_ALREADY_DECIDED');
    });
  });
}
