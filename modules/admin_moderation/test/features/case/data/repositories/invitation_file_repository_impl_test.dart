import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/invitation_file_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/repositories/invitation_file_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_invitation_file_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements InvitationFileRemoteDataSource {}

class _FakeBody extends Fake
    implements AdminReportInvitationFileResolveRequest {}

void main() {
  setUpAll(() => registerFallbackValue(_FakeBody()));

  late _MockSource source;
  late InvitationFileRepositoryImpl repository;
  late FakeInvitationFileRemoteDataSource fake;

  setUp(() {
    source = _MockSource();
    repository = InvitationFileRepositoryImpl(source);
    final now = DateTime.utc(2026, 11, 27, 10);
    fake = FakeInvitationFileRemoteDataSource.withClock(
      FakeCaseRemoteDataSource.withClock(() => now),
      () => now,
      null,
    );
  });

  test('the file is mapped with its reports, history and cooldowns', () async {
    when(() => source.getFile('file-2'))
        .thenAnswer((_) => fake.getFile('file-2'));

    final file = (await repository.getFile('file-2')).getOrElse(
      () => throw StateError('failed'),
    );

    expect(file.status, InvitationFileStatus.open);
    expect(file.sender.displayName, 'Dana');
    expect(file.reports, hasLength(3));
    expect(
      file.history.cooldowns.single.source,
      SenderCooldownSource.automated,
    );
    expect(file.activeAutomatedCooldown, isNotNull);
  });

  test('the resolution is sent as the contract body', () async {
    when(
      () => source.resolve(
        groupId: any(named: 'groupId'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) => fake.getFile('file-1'));

    await repository.resolve(
      const InvitationFileResolution(
        groupId: 'file-1',
        decision: InvitationFileDecision.invitationCooldown,
        ruleCode: 'R11',
        reason: 'Facts.',
        cooldownDays: 14,
        templateId: 'template-1',
      ),
    );

    final body =
        verify(
              () => source.resolve(
                groupId: 'file-1',
                body: captureAny(named: 'body'),
              ),
            ).captured.single
            as AdminReportInvitationFileResolveRequest;
    expect(
      body.decision,
      AdminReportInvitationFileResolveRequestDecision.invitationCooldown,
    );
    expect(body.ruleCode?.value, 'R11');
    expect(body.reason, 'Facts.');
    expect(body.cooldownDays, 14);
    expect(body.templateId, 'template-1');
  });

  test('the server error code comes back on the failure', () async {
    when(() => source.getFile('file-9')).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports/invitation-files/file-9',
        statusCode: 404,
        errorCode: 'ADMIN_REPORT_FILE_NOT_FOUND',
      ),
    );

    final result = await repository.getFile('file-9');

    final failure = result.fold((f) => f, (_) => null);
    expect(
      failure is AdminApiFailure ? failure.errorCode : null,
      'ADMIN_REPORT_FILE_NOT_FOUND',
    );
  });

  test('a malformed id reads as not found', () async {
    when(() => source.getFile(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports',
        statusCode: 422,
        errorCode: 'VALIDATION_FAILED',
      ),
    );

    final failure = (await repository.getFile('not-an-id')).fold(
      (failure) => failure,
      (_) => fail('failed'),
    );

    expect(failure.details?.statusCode, 404);
    expect(
      failure is AdminApiFailure ? failure.errorCode : null,
      'ADMIN_REPORT_FILE_NOT_FOUND',
    );
  });
}
