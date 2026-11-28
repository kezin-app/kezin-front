import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/appeal_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class DecideAppealParams extends Equatable {
  const DecideAppealParams({
    required this.detail,
    required this.outcome,
    required this.ruleCode,
    required this.reason,
    required this.templateId,
    required this.text,
  });

  /// The appeal as the moderator saw it: its kind, status and outcome.
  final CaseDetail detail;
  final AppealOutcome outcome;
  final String? ruleCode;
  final String reason;
  final String? templateId;
  final String text;

  @override
  List<Object?> get props => [
    detail,
    outcome,
    ruleCode,
    reason,
    templateId,
    text,
  ];
}

/// Decides an appeal or an objection to an automated decision "Upheld" or
/// "Rejected" and sends the reply (BRQ-13 A4, A10; BRQ-11 S4, AC9). Support
/// is read-only: with that role (or nobody signed in) it makes no request
/// and fails as forbidden (BRQ-13 4.2). Before any request it refuses what
/// the server would refuse: a case that is not a decidable appeal
/// (`ADMIN_REPORT_NOT_AN_APPEAL`, `ADMIN_REPORT_CASE_CLOSED`), a missing rule
/// or reason (`ADMIN_REPORT_RULE_REQUIRED`), template
/// (`ADMIN_REPORT_TEMPLATE_NOT_FOUND`) or an empty or unfinished text. The
/// revert of the subject, the 24-hour pause and the user's notification are
/// the server's.
@lazySingleton
class DecideAppealUseCase extends UseCase<CaseDetail, DecideAppealParams> {
  DecideAppealUseCase(this._repository, this._session);

  final AppealRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CaseDetail> call(DecideAppealParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final detail = params.detail;
    if (!detail.isAppeal) {
      return Left(_failure(source, 409, 'ADMIN_REPORT_NOT_AN_APPEAL'));
    }
    if (!detail.canDecideAppeal) {
      return Left(
        _failure(
          source,
          409,
          detail.status == ReportCaseStatus.closed ||
                  detail.status == ReportCaseStatus.answered
              ? 'ADMIN_REPORT_CASE_CLOSED'
              : 'ADMIN_REPORT_NOT_AN_APPEAL',
        ),
      );
    }
    final errors = AppealRules.validate(
      outcome: params.outcome,
      ruleCode: params.ruleCode,
      reason: params.reason,
      templateId: params.templateId,
      text: params.text,
    );
    final ruleCode = params.ruleCode;
    final templateId = params.templateId;
    if (errors.contains(AppealFieldError.ruleMissing) ||
        errors.contains(AppealFieldError.reasonMissing) ||
        ruleCode == null) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_RULE_REQUIRED'));
    }
    if (errors.contains(AppealFieldError.templateMissing) ||
        templateId == null) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_TEMPLATE_NOT_FOUND'));
    }
    if (errors.isNotEmpty) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.decideAppeal(
      AppealDecisionRequest(
        caseId: detail.caseId,
        outcome: params.outcome,
        ruleCode: ruleCode,
        reason: params.reason.trim(),
        templateId: templateId,
        text: params.text.trim(),
      ),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.failure(
            'decide_appeal',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (_) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.success(
            'decide_appeal',
            properties: {
              'outcome': params.outcome.name,
              'subject': detail.appealSubject?.type.name,
            },
          ),
        ),
      ),
    );
    return result;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
