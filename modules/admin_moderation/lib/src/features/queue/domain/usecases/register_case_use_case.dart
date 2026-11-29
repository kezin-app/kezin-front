import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/queue/domain/analytics/queue_events.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/domain/repositories/case_registration_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Registers a guest e-mail complaint or a case staff found themselves
/// (BRQ-13 4.3, §5; D-21). Support is read-only: with that role (or nobody
/// signed in) it makes no request and fails as forbidden. What the server
/// would refuse for its shape is refused before any request: a guest
/// complaint needs a valid address and a receipt time that is not in the
/// future, the category must be one of R1 to R17, the description 20 to
/// 1000 characters and a target other than the platform needs its id
/// (`VALIDATION_ERROR`, `REPORT_CATEGORY_NOT_ALLOWED`,
/// `REPORT_TARGET_ID_REQUIRED`). A staff case is received now and has no
/// reporter address. The legal deadline in the answer is the server's.
@lazySingleton
class RegisterCaseUseCase extends UseCase<RegisteredCase, CaseRegistration> {
  RegisterCaseUseCase(this._repository, this._session);

  final CaseRegistrationRepository _repository;
  final AdminStaffSessionContract _session;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _category = RegExp(r'^R([1-9]|1[0-7])$');

  @override
  FutureEither<RegisteredCase> call(CaseRegistration params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final isGuest = params.kind == CaseRegistrationKind.guestComplaint;
    final email = params.reporterEmail?.trim() ?? '';
    final description = params.description.trim();
    final now = DateTime.now().toUtc();
    final receivedAt = params.receivedAt?.toUtc();
    if (!_category.hasMatch(params.categoryCode ?? '')) {
      return Left(_failure(source, 422, 'REPORT_CATEGORY_NOT_ALLOWED'));
    }
    final targetId = params.targetId?.trim() ?? '';
    if (params.targetType != ReportTargetType.platform && targetId.isEmpty) {
      return Left(_failure(source, 422, 'REPORT_TARGET_ID_REQUIRED'));
    }
    if (description.length < CaseRegistrationRules.descriptionMinLength ||
        description.length > CaseRegistrationRules.descriptionMaxLength ||
        (isGuest &&
            (!_email.hasMatch(email) ||
                email.length > CaseRegistrationRules.emailMaxLength ||
                receivedAt == null ||
                receivedAt.isAfter(now)))) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.register(
      CaseRegistration(
        kind: params.kind,
        reporterEmail: isGuest ? email : null,
        receivedAt: isGuest ? receivedAt : now,
        targetType: params.targetType,
        targetId: params.targetType == ReportTargetType.platform
            ? null
            : targetId,
        categoryCode: params.categoryCode,
        description: description,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => RegisterCaseUseCaseEvent.failure(
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => RegisterCaseUseCaseEvent.success(
            properties: {'kind': params.kind.name},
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
