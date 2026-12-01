import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Changes the value of a server parameter, for example ending the pilot
/// pre-publication review with `events.pilot_pre_review_enabled = false`
/// (BRQ-04 S1.5, A14; BRQ-13 R3, R4, R6). Super admin and admin only. A value
/// of the wrong type for the parameter is refused before any request as
/// `APP_CONFIG_VALUE_TYPE_MISMATCH` and a reason shorter than 5 or longer
/// than 1000 characters as `VALIDATION_ERROR`, as the server would; whether
/// the key exists is the server's to say (`APP_CONFIG_KEY_UNKNOWN`). The
/// server keeps the two-person, gender-restricted and ambiguous-match events
/// in review whatever the value.
@lazySingleton
class UpdateParameterUseCase extends UseCase<ServerParameter, ParameterEdit> {
  UpdateParameterUseCase(this._repository, this._session);

  final ServerConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<ServerParameter> call(ParameterEdit params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final reason = params.reason.trim();
    if (reason.length < ServerConfigRules.reasonMinLength ||
        reason.length > ServerConfigRules.reasonMaxLength) {
      return Left(LogFilterRules.invalid(source));
    }
    final matches = switch (params.type) {
      ParameterType.boolean =>
        params.boolValue != null && params.intValue == null,
      ParameterType.integer =>
        params.intValue != null && params.boolValue == null,
    };
    if (!matches) {
      return Left(
        LogFilterRules.unprocessable(source, 'APP_CONFIG_VALUE_TYPE_MISMATCH'),
      );
    }
    return trackComplianceResult(
      'update_parameter',
      await _repository.updateParameter(
        ParameterEdit(
          key: params.key,
          type: params.type,
          boolValue: params.boolValue,
          intValue: params.intValue,
          reason: reason,
        ),
      ),
      properties: {'type': params.type.value},
    );
  }
}
