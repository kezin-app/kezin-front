import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/age_check_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Records the outcome of the age check of a suspected minor (BRQ-13 A7;
/// BRQ-01 A15): "Refuted" restores the account, "Confirmed minor" leads to
/// the deletion and the 30-day phone flag, both are the server's. Support is
/// read-only: with that role (or nobody signed in) it makes no request and
/// fails as forbidden. A missing rule or reason is refused before any
/// request (`ADMIN_REPORT_RULE_REQUIRED`). The case is reloaded afterwards,
/// so the screen shows what the server has; a failed reload leaves the
/// detail empty and the screen reloads it.
@lazySingleton
class ResolveAgeCheckUseCase extends UseCase<AppliedAction, AgeCheckRequest> {
  ResolveAgeCheckUseCase(this._ageChecks, this._cases, this._session);

  final AgeCheckRepository _ageChecks;
  final CaseRepository _cases;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AppliedAction> call(AgeCheckRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason?.trim() ?? '';
    final evidence = params.evidenceRef?.trim() ?? '';
    if (ModerationRule.byCode(params.ruleCode) == null ||
        reason.isEmpty ||
        reason.length > ActionRules.reasonMaxLength ||
        evidence.length > ActionRules.evidenceMaxLength) {
      return Left(_failure(source, 422, 'ADMIN_REPORT_RULE_REQUIRED'));
    }
    final result = await _ageChecks.resolve(
      AgeCheckRequest(
        caseId: params.caseId,
        actionId: params.actionId,
        resolution: params.resolution,
        ruleCode: params.ruleCode,
        reason: reason,
        evidenceRef: evidence.isEmpty ? null : evidence,
      ),
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            CaseUseCaseEvent.failure(
              'resolve_age_check',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Future.value(Left<Failure, AppliedAction>(failure));
      },
      (action) async {
        final reloaded = await _cases.getCase(params.caseId);
        unawaited(
          Analytics.track(
            CaseUseCaseEvent.success(
              'resolve_age_check',
              properties: {'outcome': params.resolution.name},
            ),
          ),
        );
        return Right(
          AppliedAction(
            action: action,
            detail: reloaded.fold((_) => null, (detail) => detail),
          ),
        );
      },
    );
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
