import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_invitation_files.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_invitation_file_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _code(DioException error) {
  final data = error.response?.data;
  if (data is! Map<String, Object?>) return null;
  final details = data['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

AdminReportInvitationFileResolveRequest _request(
  AdminReportInvitationFileResolveRequestDecision decision, {
  String? rule = 'R11',
  String? reason = 'Unwanted invitations.',
  int? days,
  String template = FakeReplyRemoteDataSource.fileActionTakenTemplateId,
}) => AdminReportInvitationFileResolveRequest(
  decision: decision,
  ruleCode: rule == null ? null : AdminReportRuleCode(rule),
  reason: reason,
  cooldownDays: days,
  templateId: template,
);

void main() {
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeCaseReplies replies;
  late FakeCaseRemoteDataSource cases;
  late FakeInvitationFileRemoteDataSource source;

  setUp(() {
    replies = FakeCaseReplies();
    cases = FakeCaseRemoteDataSource.withClock(() => now, replies: replies);
    source = FakeInvitationFileRemoteDataSource.withClock(
      cases,
      () => now,
      null,
      files: FakeInvitationFiles(),
      replies: replies,
    );
  });

  test('file-1 holds seven reports, each with its own deadline', () async {
    final file = await source.getFile('file-1');

    expect(file.status, AdminReportInvitationFileResponseStatus.open);
    expect(file.sender.displayName, 'Marat');
    expect(file.reports, hasLength(7));
    for (final report in file.reports) {
      expect(report.dueAt.difference(report.createdAt).inDays, 20);
    }
    expect(file.senderHistory.reportedLast30Days, 7);
    expect(file.senderHistory.cooldowns.any((c) => c.active), isFalse);
    expect(file.earlierRestrictions, hasLength(1));
  });

  test('file-2 shows the automatic cooldown that is already active', () async {
    final file = await source.getFile('file-2');

    expect(file.reports, hasLength(3));
    expect(
      file.senderHistory.cooldowns.single.source,
      AdminReportCooldownSource.automated,
    );
    expect(file.senderHistory.cooldowns.single.active, isTrue);
  });

  test('an unknown file is not found', () async {
    DioException? error;
    try {
      await source.getFile('file-9');
    } on DioException catch (e) {
      error = e;
    }

    expect(error?.response?.statusCode, 404);
    expect(error == null ? null : _code(error), 'ADMIN_REPORT_FILE_NOT_FOUND');
  });

  test('a cooldown writes one action and answers every reporter', () async {
    final file = await source.resolve(
      groupId: 'file-1',
      body: _request(
        AdminReportInvitationFileResolveRequestDecision.invitationCooldown,
        days: 14,
      ),
    );

    expect(file.status, AdminReportInvitationFileResponseStatus.replied);
    expect(
      file.decision,
      AdminReportInvitationFileResponseDecision.invitationCooldown,
    );
    final written = file.earlierRestrictions.last;
    expect(written.groupId, 'file-1');
    expect(written.endsAt, now.add(const Duration(days: 14)));
    expect(
      file.senderHistory.cooldowns.any(
        (c) => c.source == AdminReportCooldownSource.moderator && c.active,
      ),
      isTrue,
    );
    for (final report in file.reports) {
      final reply = replies.of(report.caseId);
      expect(reply?.outcome, AdminReportOutcome.actionTaken);
      expect(reply?.text, contains(report.caseNumber));
    }
  });

  test('no violation says only that, with no action', () async {
    final file = await source.resolve(
      groupId: 'file-1',
      body: _request(
        AdminReportInvitationFileResolveRequestDecision.noViolation,
        rule: null,
        reason: null,
        template: FakeReplyRemoteDataSource.fileNoViolationTemplateId,
      ),
    );

    expect(file.earlierRestrictions, hasLength(1));
    expect(
      replies.of(file.reports.first.caseId)?.outcome,
      AdminReportOutcome.noViolationFound,
    );
  });

  test('a warning writes one warn action', () async {
    final file = await source.resolve(
      groupId: 'file-1',
      body: _request(AdminReportInvitationFileResolveRequestDecision.warning),
    );

    expect(
      file.earlierRestrictions.last.actionType,
      AdminReportActionType.warn,
    );
  });

  test(
    'the cooldown confirms the active automatic one: no second action',
    () async {
      final file = await source.resolve(
        groupId: 'file-2',
        body: _request(
          AdminReportInvitationFileResolveRequestDecision.invitationCooldown,
        ),
      );

      expect(file.earlierRestrictions, isEmpty);
      expect(file.senderHistory.cooldowns, hasLength(1));
      expect(
        replies.of(file.reports.first.caseId)?.outcome,
        AdminReportOutcome.actionTaken,
      );
    },
  );

  test('a decided file takes no second decision', () async {
    final body = _request(
      AdminReportInvitationFileResolveRequestDecision.warning,
    );
    await source.resolve(groupId: 'file-1', body: body);

    DioException? error;
    try {
      await source.resolve(groupId: 'file-1', body: body);
    } on DioException catch (e) {
      error = e;
    }

    expect(error?.response?.statusCode, 409);
    expect(
      error == null ? null : _code(error),
      'ADMIN_REPORT_FILE_ALREADY_DECIDED',
    );
  });

  test(
    'the server refuses a missing rule, bad days and an unknown template',
    () async {
      Future<String?> codeOf(
        AdminReportInvitationFileResolveRequest body,
      ) async {
        try {
          await source.resolve(groupId: 'file-1', body: body);
        } on DioException catch (e) {
          return _code(e);
        }
        return null;
      }

      expect(
        await codeOf(
          _request(
            AdminReportInvitationFileResolveRequestDecision.warning,
            rule: null,
          ),
        ),
        'ADMIN_REPORT_RULE_REQUIRED',
      );
      expect(
        await codeOf(
          _request(
            AdminReportInvitationFileResolveRequestDecision.invitationCooldown,
            days: 31,
          ),
        ),
        'ADMIN_REPORT_DURATION_INVALID',
      );
      expect(
        await codeOf(
          _request(
            AdminReportInvitationFileResolveRequestDecision.warning,
            template: 'nope',
          ),
        ),
        'ADMIN_REPORT_TEMPLATE_NOT_FOUND',
      );
    },
  );

  test(
    'the file leaves the queue once every member case is answered',
    () async {
      await source.resolve(
        groupId: 'file-1',
        body: _request(AdminReportInvitationFileResolveRequestDecision.warning),
      );

      final member = await cases.getCase('case-file-1-1');
      expect(member.status, AdminReportCaseStatus.answered);
    },
  );
}
