// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/invitation_file_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_invitation_files.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_reply_remote_data_source.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_get_invitation_file` and
/// `admin_reports_resolve_invitation_file` until the reports backend exists.
/// It plays the server. The files are the invitation files of the fake queue
/// (`file-1`, 7 reports, and `file-2`, 3 reports whose automatic cooldown is
/// already active, BRQ-13 A25); the reports are the member cases the fake
/// case source lists, each with its own deadline. A decision checks the file
/// (`ADMIN_REPORT_FILE_NOT_FOUND`, `ADMIN_REPORT_FILE_ALREADY_DECIDED`), the
/// rule and reason of a measure (`ADMIN_REPORT_RULE_REQUIRED`), the days of a
/// cooldown (`ADMIN_REPORT_DURATION_INVALID`, 7 to 30) and the template
/// (`ADMIN_REPORT_TEMPLATE_NOT_FOUND`), then answers every member case with
/// the template text, "Action taken" or "No violation found" (R15), each
/// stored separately in [FakeCaseReplies], so the queue and the cases agree.
class FakeInvitationFileRemoteDataSource
    implements InvitationFileRemoteDataSource {
  FakeInvitationFileRemoteDataSource(
    CaseRemoteDataSource cases,
    FakeInvitationFiles files,
    FakeCaseReplies replies,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
        files: files,
        replies: replies,
      );

  @visibleForTesting
  FakeInvitationFileRemoteDataSource.withClock(
    this._cases,
    this._now,
    this._session, {
    this.delay = Duration.zero,
    FakeInvitationFiles? files,
    FakeCaseReplies? replies,
  }) : _files = files ?? FakeInvitationFiles(),
       _replies = replies ?? FakeCaseReplies();

  final CaseRemoteDataSource _cases;
  final DateTime Function() _now;
  final Duration delay;
  final FakeInvitationFiles _files;
  final FakeCaseReplies _replies;
  final AdminStaffSessionContract? _session;

  /// The file whose third report within 30 days applied the automatic
  /// cooldown.
  static const automatedCooldownGroupId = 'file-2';

  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );
  static const _senders = {
    'file-1': PersonRef(
      userId: 'fake-user-marat',
      displayName: 'Marat',
      avatar: null,
      isDeleted: false,
    ),
    'file-2': PersonRef(
      userId: 'fake-user-dana',
      displayName: 'Dana',
      avatar: null,
      isDeleted: false,
    ),
  };
  static const _appealWindow = Duration(days: 14);

  static const getOp = 'moderation_invitation_file.get';
  static const resolveOp = 'moderation_invitation_file.resolve';

  @override
  Future<AdminReportInvitationFileResponse> getFile(String groupId) async {
    await FakeCallControl.instance.enter(getOp);
    await _wait();
    return _build(groupId);
  }

  @override
  Future<AdminReportInvitationFileResponse> resolve({
    required String groupId,
    required AdminReportInvitationFileResolveRequest body,
  }) async {
    await FakeCallControl.instance.enter(resolveOp);
    await _wait();
    final file = await _build(groupId);
    if (file.status != AdminReportInvitationFileResponseStatus.open) {
      throw _error(409, 'ADMIN_REPORT_FILE_ALREADY_DECIDED', groupId, 'POST');
    }
    const templates = FakeReplyRemoteDataSource.invitationFileTemplates;
    final template = templates
        .where((t) => t.templateId == body.templateId)
        .firstOrNull;
    if (template == null) {
      throw _error(422, 'ADMIN_REPORT_TEMPLATE_NOT_FOUND', groupId, 'POST');
    }
    final isNoViolation =
        body.decision ==
        AdminReportInvitationFileResolveRequestDecision.noViolation;
    final isCooldown =
        body.decision ==
        AdminReportInvitationFileResolveRequestDecision.invitationCooldown;
    if (!isNoViolation &&
        (body.ruleCode == null || (body.reason ?? '').trim().isEmpty)) {
      throw _error(422, 'ADMIN_REPORT_RULE_REQUIRED', groupId, 'POST');
    }
    final confirms =
        isCooldown &&
        file.senderHistory.cooldowns.any(
          (c) => c.active && c.source == AdminReportCooldownSource.automated,
        );
    final days = body.cooldownDays;
    if (isCooldown && !confirms && (days == null || days < 7 || days > 30)) {
      throw _error(422, 'ADMIN_REPORT_DURATION_INVALID', groupId, 'POST');
    }
    final now = _now().toUtc();
    final staff = _session?.currentStaff;
    final by = staff == null
        ? _staffFallback
        : AdminReportStaffRef(
            userId: staff.userId,
            displayName: staff.displayName,
            role: _role(staff.role),
          );
    _files.save(
      groupId,
      FakeFileResolution(
        decision: body.decision,
        decidedAt: now,
        decidedBy: by,
        ruleCode: body.ruleCode?.value,
        reason: body.reason?.trim(),
        cooldownUntil: isCooldown && !confirms && days != null
            ? now.add(Duration(days: days))
            : null,
        confirmedAutomated: confirms,
      ),
    );
    final reply = FakeReplyResult(
      outcome: isNoViolation
          ? AdminReportOutcome.noViolationFound
          : AdminReportOutcome.actionTaken,
      isBadFaith: false,
      text: template.body,
      repliedAt: now,
      repliedBy: by,
      appealUntil: now.add(_appealWindow),
    );
    for (final report in file.reports) {
      _replies.save(
        report.caseId,
        FakeReplyResult(
          outcome: reply.outcome,
          isBadFaith: false,
          text: template.body.replaceAll('{case_number}', report.caseNumber),
          repliedAt: now,
          repliedBy: by,
          appealUntil: reply.appealUntil,
        ),
      );
    }
    return _build(groupId);
  }

  Future<AdminReportInvitationFileResponse> _build(String groupId) async {
    final now = _now().toUtc();
    final queued = FakeReportSeed.seed(now)
        .where(
          (item) =>
              item.itemKind == AdminReportQueueItemKind.invitationFile &&
              item.caseGroupId == groupId,
        )
        .firstOrNull;
    final sender = _senders[groupId];
    if (queued == null || sender == null) {
      throw _error(404, 'ADMIN_REPORT_FILE_NOT_FOUND', groupId, 'GET');
    }
    final members = await _cases.listCases(
      CaseListRemoteRequest(
        pageNumber: 1,
        limit: ReplyRemoteDataSourceImpl.templateLimit,
        caseGroupId: groupId,
      ),
    );
    final items = [...members.items]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final resolution = _files.of(groupId);
    final reports = [
      for (final item in items)
        AdminReportInvitationFileReport(
          caseId: item.caseId,
          caseNumber: item.caseNumber,
          reporter: item.reporter,
          invitationId: 'fake-invitation-${item.caseId}',
          event: null,
          createdAt: item.createdAt,
          dueAt: item.dueAt,
          status: item.status,
        ),
    ];
    final automated = groupId == automatedCooldownGroupId;
    final deadlines = queued.deadlines;
    return AdminReportInvitationFileResponse(
      groupId: groupId,
      status:
          _files.forcedStatusOf(groupId) ??
          (resolution == null
              ? AdminReportInvitationFileResponseStatus.open
              : AdminReportInvitationFileResponseStatus.replied),
      decision: switch (resolution?.decision) {
        AdminReportInvitationFileResolveRequestDecision.noViolation =>
          AdminReportInvitationFileResponseDecision.noViolation,
        AdminReportInvitationFileResolveRequestDecision.warning =>
          AdminReportInvitationFileResponseDecision.warning,
        AdminReportInvitationFileResolveRequestDecision.invitationCooldown =>
          AdminReportInvitationFileResponseDecision.invitationCooldown,
        null => null,
      },
      sender: sender,
      openedAt: deadlines.createdAt,
      decidedAt: resolution?.decidedAt,
      closedAt: null,
      nearestDueAt: deadlines.legalDueAt,
      isOverdue: deadlines.isOverdue,
      reports: reports,
      senderHistory: AdminReportSenderHistory(
        sentTotal: automated ? 64 : 112,
        sentLast30Days: automated ? 41 : 58,
        reportedLast30Days: reports.length,
        cooldowns: [
          if (automated)
            AdminReportCooldown(
              cooldownId: 'fake-cooldown-$groupId-auto',
              source: AdminReportCooldownSource.automated,
              active: true,
              appliedAt: now.subtract(const Duration(days: 1)),
              until: now.add(const Duration(days: 6)),
            )
          else
            AdminReportCooldown(
              cooldownId: 'fake-cooldown-$groupId-old',
              source: AdminReportCooldownSource.moderator,
              active: false,
              appliedAt: now.subtract(const Duration(days: 70)),
              until: now.subtract(const Duration(days: 63)),
            ),
          if (resolution?.cooldownUntil case final until?)
            AdminReportCooldown(
              cooldownId: 'fake-cooldown-$groupId-moderator',
              source: AdminReportCooldownSource.moderator,
              active: true,
              appliedAt: resolution?.decidedAt ?? now,
              until: until,
            ),
        ],
      ),
      earlierRestrictions: [
        if (!automated) _earlierWarning(groupId, sender, now),
        if (resolution != null && !resolution.confirmedAutomated)
          ?_decisionAction(groupId, sender, resolution),
      ],
    );
  }

  /// The action a warning or a cooldown writes, with the file's group id;
  /// "No violation" and a confirmed automatic cooldown write none (A25).
  AdminReportActionResponse? _decisionAction(
    String groupId,
    PersonRef sender,
    FakeFileResolution resolution,
  ) {
    final cooldown =
        resolution.decision ==
        AdminReportInvitationFileResolveRequestDecision.invitationCooldown;
    if (resolution.decision ==
        AdminReportInvitationFileResolveRequestDecision.noViolation) {
      return null;
    }
    final at = resolution.decidedAt;
    return AdminReportActionResponse(
      moderationActionId: 'fake-action-$groupId-decision',
      caseId: null,
      groupId: groupId,
      actorKind: AdminReportActionResponseActorKind.staff,
      actor: resolution.decidedBy,
      actionType: cooldown
          ? AdminReportActionType.restrict
          : AdminReportActionType.warn,
      restrictionKind: cooldown
          ? AdminReportRestrictionKind.invitationCooldown
          : null,
      targetType: AdminReportActionTargetType.user,
      targetId: sender.userId,
      subject: sender,
      ruleCode: switch (resolution.ruleCode) {
        final code? => AdminReportRuleCode(code),
        null => null,
      },
      reason: resolution.reason,
      severity: AdminReportSeverity.s3,
      isInterim: false,
      isSuspectedMinor: false,
      ageCheckDueAt: null,
      ageCheckOutcome: null,
      startsAt: at,
      endsAt: resolution.cooldownUntil,
      appealUntil: null,
      revertsActionId: null,
      revertedByActionId: null,
      automatedDecisionId: null,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
      restoreReason: null,
      rejectedAt: null,
      rejectionReason: null,
      status: AdminReportActionStatus.active,
      createdAt: at,
    );
  }

  AdminReportActionResponse _earlierWarning(
    String groupId,
    PersonRef sender,
    DateTime now,
  ) {
    final createdAt = now.subtract(const Duration(days: 70));
    return AdminReportActionResponse(
      moderationActionId: 'fake-action-$groupId-warning',
      caseId: null,
      groupId: null,
      actorKind: AdminReportActionResponseActorKind.staff,
      actor: FakeReportSeed.admin,
      actionType: AdminReportActionType.warn,
      restrictionKind: null,
      targetType: AdminReportActionTargetType.user,
      targetId: sender.userId,
      subject: sender,
      ruleCode: const AdminReportRuleCode('R11'),
      reason: 'Repeated invitations to people who did not know the sender.',
      severity: AdminReportSeverity.s3,
      isInterim: false,
      isSuspectedMinor: false,
      ageCheckDueAt: null,
      ageCheckOutcome: null,
      startsAt: createdAt,
      endsAt: null,
      appealUntil: null,
      revertsActionId: null,
      revertedByActionId: null,
      automatedDecisionId: null,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
      restoreReason: null,
      rejectedAt: null,
      rejectionReason: null,
      status: AdminReportActionStatus.ended,
      createdAt: createdAt,
    );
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

  DioException _error(int status, String code, String groupId, String method) =>
      fakeAdminApiError(
        path: '/v1/admin/reports/invitation-files/$groupId',
        method: method,
        statusCode: status,
        errorCode: code,
      );
}
