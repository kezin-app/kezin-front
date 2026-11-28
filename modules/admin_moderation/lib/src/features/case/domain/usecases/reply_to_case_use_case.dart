import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_rules.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ReplyToCaseParams extends Equatable {
  const ReplyToCaseParams({
    required this.detail,
    required this.outcome,
    required this.templateId,
    required this.text,
    this.applyToGroup = false,
    this.isBadFaith = false,
  });

  /// The case as the moderator saw it: its kind, status and actions.
  final CaseDetail detail;
  final CaseOutcome outcome;
  final String templateId;
  final String text;
  final bool applyToGroup;
  final bool isBadFaith;

  @override
  List<Object?> get props => [
    detail,
    outcome,
    templateId,
    text,
    applyToGroup,
    isBadFaith,
  ];
}

/// Sends the reasoned reply to the reporter and closes the decision
/// (BRQ-13 S1 steps 5-6; BRQ-11 A8, R4). Support is read-only: with that
/// role (or nobody signed in) it makes no request and fails as forbidden
/// (BRQ-13 4.2). Before any request it refuses a reply the server would
/// refuse: a case that cannot be answered (`ADMIN_REPORT_REPLY_NOT_ALLOWED`),
/// "Action taken" without an action on the case
/// (`ADMIN_REPORT_ACTION_REQUIRED`), a missing template or an empty or
/// unfinished text. The group flag is sent only for a case in a group made
/// of reports on one target, and the bad-faith flag only with "No violation
/// found". The reporter's notification is the server's.
@lazySingleton
class ReplyToCaseUseCase extends UseCase<CaseDetail, ReplyToCaseParams> {
  ReplyToCaseUseCase(this._repository, this._session);

  final ReplyRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CaseDetail> call(ReplyToCaseParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final detail = params.detail;
    if (!detail.canReply) {
      return Left(_failure(source, 409, 'ADMIN_REPORT_REPLY_NOT_ALLOWED'));
    }
    if (params.outcome == CaseOutcome.actionTaken &&
        !ReplyRules.hasActionTaken(detail)) {
      return Left(_failure(source, 409, 'ADMIN_REPORT_ACTION_REQUIRED'));
    }
    final errors = ReplyRules.validate(
      outcome: params.outcome,
      templateId: params.templateId,
      text: params.text,
    );
    if (errors.isNotEmpty) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final group = detail.group;
    final inTargetGroup =
        group != null &&
        group.kind == CaseGroupKind.target &&
        group.status == CaseGroupStatus.open;
    final result = await _repository.replyToCase(
      ReplyRequest(
        caseId: detail.caseId,
        outcome: params.outcome,
        templateId: params.templateId,
        text: params.text.trim(),
        applyToGroup: params.applyToGroup && inTargetGroup,
        isBadFaith:
            params.isBadFaith && params.outcome == CaseOutcome.noViolationFound,
      ),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.failure(
            'reply',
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
            'reply',
            properties: {
              'outcome': params.outcome.name,
              'group': params.applyToGroup && inTargetGroup,
              'bad_faith': params.isBadFaith,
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
