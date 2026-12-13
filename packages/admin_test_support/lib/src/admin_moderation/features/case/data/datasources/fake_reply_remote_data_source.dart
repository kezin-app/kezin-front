// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_list_reply_templates` and
/// `admin_reports_reply_to_case` until the reports backend exists. It plays
/// the server: three reporter templates in English (the real ones come
/// localized for `Accept-Language`), and a reply that checks the case
/// (`REPORT_CASE_NOT_FOUND`, `ADMIN_REPORT_CASE_CLOSED`,
/// `ADMIN_REPORT_REPLY_NOT_ALLOWED` for a kind that is not answered here, a
/// status that is not received, triaged or decided, or a reply already
/// sent), the template (`ADMIN_REPORT_TEMPLATE_NOT_FOUND`), "Action taken"
/// without an action (`ADMIN_REPORT_ACTION_REQUIRED`) and an empty text
/// (`VALIDATION_ERROR`). The reply is kept in [FakeCaseReplies]: the case
/// becomes answered with the reply and `appeal_until` 14 days ahead, and
/// with `apply_to_group` every open member case of the group gets the same
/// reply, each stored separately (BRQ-13 A3).
class FakeReplyRemoteDataSource implements ReplyRemoteDataSource {
  FakeReplyRemoteDataSource(
    CaseRemoteDataSource cases,
    FakeCaseReplies replies,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
        replies: replies,
      );

  @visibleForTesting
  FakeReplyRemoteDataSource.withClock(
    this._cases,
    this._now,
    this._session, {
    this.delay = Duration.zero,
    FakeCaseReplies? replies,
  }) : _replies = replies ?? FakeCaseReplies();

  final CaseRemoteDataSource _cases;
  final DateTime Function() _now;
  final Duration delay;
  final FakeCaseReplies _replies;
  final AdminStaffSessionContract? _session;

  static const _appealWindow = Duration(days: 14);
  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  /// The seeded templates.
  static const actionTakenTemplateId = 'fake-template-action-taken';
  static const noViolationTemplateId = 'fake-template-no-violation';
  static const shortTemplateId = 'fake-template-short';

  /// The seeded appeal templates (purpose `appeal_reply`).
  static const appealUpheldTemplateId = 'fake-template-appeal-upheld';
  static const appealRejectedTemplateId = 'fake-template-appeal-rejected';
  static const appealShortTemplateId = 'fake-template-appeal-short';

  /// The seeded invitation-file templates (purpose `invitation_file_reply`):
  /// they say only "Action taken" or "No violation found" (BRQ-13 R15).
  static const fileActionTakenTemplateId = 'fake-template-file-action-taken';
  static const fileNoViolationTemplateId = 'fake-template-file-no-violation';

  static const invitationFileTemplates = [
    AdminReportReplyTemplate(
      templateId: fileActionTakenTemplateId,
      purpose: AdminReportTemplatePurpose.invitationFileReply,
      outcome: AdminReportReplyTemplateOutcome.actionTaken,
      title: 'Action taken',
      body:
          'Thank you for your report {case_number}. We reviewed it and took '
          'action under the Community Rules.',
    ),
    AdminReportReplyTemplate(
      templateId: fileNoViolationTemplateId,
      purpose: AdminReportTemplatePurpose.invitationFileReply,
      outcome: AdminReportReplyTemplateOutcome.noViolationFound,
      title: 'No violation found',
      body:
          'Thank you for your report {case_number}. We reviewed it and found '
          'no violation of the Community Rules.',
    ),
  ];

  static const appealTemplates = [
    AdminReportReplyTemplate(
      templateId: appealUpheldTemplateId,
      purpose: AdminReportTemplatePurpose.appealReply,
      outcome: AdminReportReplyTemplateOutcome.upheld,
      title: 'Appeal upheld',
      body:
          'Thank you for your appeal {case_number}. We reviewed the decision '
          'again and reversed it. The measure has been lifted.',
    ),
    AdminReportReplyTemplate(
      templateId: appealRejectedTemplateId,
      purpose: AdminReportTemplatePurpose.appealReply,
      outcome: AdminReportReplyTemplateOutcome.rejected,
      title: 'Appeal rejected',
      body:
          'Thank you for your appeal {case_number}. We reviewed the decision '
          'again and it stays in place under the Community Rules.',
    ),
    AdminReportReplyTemplate(
      templateId: appealShortTemplateId,
      purpose: AdminReportTemplatePurpose.appealReply,
      outcome: null,
      title: 'Short appeal reply',
      body: 'Thank you for your appeal {case_number}. We have decided on it.',
    ),
  ];

  static const _templates = [
    AdminReportReplyTemplate(
      templateId: actionTakenTemplateId,
      purpose: AdminReportTemplatePurpose.reporterReply,
      outcome: AdminReportReplyTemplateOutcome.actionTaken,
      title: 'Action taken',
      body:
          'Thank you for your report {case_number}. We reviewed it and took '
          'action under the Community Rules. For privacy, we cannot share '
          'details about the person concerned.',
    ),
    AdminReportReplyTemplate(
      templateId: noViolationTemplateId,
      purpose: AdminReportTemplatePurpose.reporterReply,
      outcome: AdminReportReplyTemplateOutcome.noViolationFound,
      title: 'No violation found',
      body:
          'Thank you for your report {case_number}. We reviewed it and found '
          'no violation of the Community Rules. If you disagree, you can '
          'appeal this decision.',
    ),
    AdminReportReplyTemplate(
      templateId: shortTemplateId,
      purpose: AdminReportTemplatePurpose.reporterReply,
      outcome: null,
      title: 'Short reply',
      body: 'Thank you for your report {case_number}. We have decided on it.',
    ),
  ];

  static const templatesOp = 'moderation_reply.templates';
  static const appealTemplatesOp = 'moderation_reply.appeal_templates';
  static const fileTemplatesOp = 'moderation_reply.file_templates';
  static const replyOp = 'moderation_reply.reply';

  @override
  Future<AdminReportReplyTemplatePageResponse> listTemplates(
    AdminReportTemplatePurpose purpose, {
    AdminReportCaseKind? caseKind,
  }) async {
    await FakeCallControl.instance.enter(
      purpose == AdminReportTemplatePurpose.reporterReply
          ? templatesOp
          : purpose == AdminReportTemplatePurpose.appealReply
          ? appealTemplatesOp
          : fileTemplatesOp,
    );
    await _wait();
    final items = switch (purpose) {
      AdminReportTemplatePurpose.appealReply => appealTemplates,
      AdminReportTemplatePurpose.invitationFileReply => invitationFileTemplates,
      // Only cases with a reporter are answered with these.
      AdminReportTemplatePurpose.reporterReply =>
        caseKind == null ||
                caseKind == AdminReportCaseKind.report ||
                caseKind == AdminReportCaseKind.guestComplaint
            ? _templates
            : const <AdminReportReplyTemplate>[],
    };
    return AdminReportReplyTemplatePageResponse(
      items: items,
      pagination: PaginationMeta(
        page: 1,
        limit: ReplyRemoteDataSourceImpl.templateLimit,
        totalItems: items.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  @override
  Future<AdminReportCaseResponse> replyToCase({
    required String caseId,
    required AdminReportReplyRequest body,
  }) async {
    await FakeCallControl.instance.enter(replyOp);
    await _wait();
    final found = await _cases.getCase(caseId);
    if (found.status == AdminReportCaseStatus.closed) {
      throw _error(409, 'ADMIN_REPORT_CASE_CLOSED', caseId);
    }
    if (!_answerable(found)) {
      throw _error(409, 'ADMIN_REPORT_REPLY_NOT_ALLOWED', caseId);
    }
    if (!_templates.any((template) => template.templateId == body.templateId)) {
      throw _error(422, 'ADMIN_REPORT_TEMPLATE_NOT_FOUND', caseId);
    }
    if (body.replyText.trim().isEmpty) {
      throw _error(422, 'VALIDATION_ERROR', caseId);
    }
    final hasAction = found.actions.any(
      (action) =>
          action.status != AdminReportActionStatus.reverted &&
          action.rejectedAt == null &&
          action.actionType != AdminReportActionType.restore,
    );
    if (body.outcome == AdminReportOutcome.actionTaken && !hasAction) {
      throw _error(409, 'ADMIN_REPORT_ACTION_REQUIRED', caseId);
    }
    final now = _now().toUtc();
    final staff = _session?.currentStaff;
    final result = FakeReplyResult(
      outcome: body.outcome,
      isBadFaith: body.isBadFaith,
      text: body.replyText.trim(),
      repliedAt: now,
      repliedBy: staff == null
          ? _staffFallback
          : AdminReportStaffRef(
              userId: staff.userId,
              displayName: staff.displayName,
              role: _role(staff.role),
            ),
      appealUntil: now.add(_appealWindow),
    );
    for (final id in await _targets(found, body.applyToGroup)) {
      _replies.save(id, result);
    }
    return _cases.getCase(caseId);
  }

  /// Whether the server answers [found] with a reply now.
  bool _answerable(AdminReportCaseResponse found) =>
      found.reply == null &&
      (found.kind == AdminReportCaseKind.report ||
          found.kind == AdminReportCaseKind.guestComplaint) &&
      (found.status == AdminReportCaseStatus.received ||
          found.status == AdminReportCaseStatus.triaged ||
          found.status == AdminReportCaseStatus.decided);

  /// The case and, with [toGroup], every other open member case of its group.
  Future<List<String>> _targets(
    AdminReportCaseResponse found,
    bool toGroup,
  ) async {
    final group = found.group;
    if (!toGroup || group == null) return [found.caseId];
    final members = await _cases.listCases(
      CaseListRemoteRequest(
        pageNumber: 1,
        limit: ReplyRemoteDataSourceImpl.templateLimit,
        caseGroupId: group.groupId,
      ),
    );
    return [
      found.caseId,
      for (final member in members.items)
        if (member.caseId != found.caseId &&
            _replies.of(member.caseId) == null &&
            (member.status == AdminReportCaseStatus.received ||
                member.status == AdminReportCaseStatus.triaged ||
                member.status == AdminReportCaseStatus.decided))
          member.caseId,
    ];
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  static StaffRole _role(AdminStaffRole role) => switch (role) {
    AdminStaffRole.superAdmin => StaffRole.superAdmin,
    AdminStaffRole.admin => StaffRole.admin,
    AdminStaffRole.moderator => StaffRole.moderator,
    AdminStaffRole.support => StaffRole.support,
  };

  DioException _error(int status, String code, String caseId) =>
      fakeAdminApiError(
        path: '/v1/admin/reports/cases/$caseId/reply',
        method: 'POST',
        statusCode: status,
        errorCode: code,
      );
}
