import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Sets the latest and minimum version of a platform (BRQ-01 S9, R15;
/// BRQ-13 R6). Super admin and admin only. A version that is not
/// `major.minor.patch` or a store address that is not a web address is
/// refused before any request as `VALIDATION_ERROR`; a minimum above the
/// latest is refused as `APP_CONFIG_VERSION_ORDER_INVALID`, as the server
/// would. Raising the minimum makes the update mandatory for older installs.
@lazySingleton
class UpdateAppVersionUseCase extends UseCase<AppConfig, AppVersionEdit> {
  UpdateAppVersionUseCase(this._repository, this._session);

  final AppConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AppConfig> call(AppVersionEdit params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final latest = params.latestVersion.trim();
    final minimum = params.minimumVersion.trim();
    final store = LogFilterRules.text(params.storeUrl);
    if (!AppConfigRules.semverPattern.hasMatch(latest) ||
        !AppConfigRules.semverPattern.hasMatch(minimum) ||
        (store != null &&
            (store.length > AppConfigRules.urlMaxLength ||
                !AppConfigRules.isHttpUrl(store)))) {
      return Left(LogFilterRules.invalid(source));
    }
    if (AppConfigRules.compareVersions(minimum, latest) > 0) {
      return Left(
        LogFilterRules.unprocessable(
          source,
          'APP_CONFIG_VERSION_ORDER_INVALID',
        ),
      );
    }
    return trackComplianceResult(
      'update_app_version',
      await _repository.updateVersion(
        AppVersionEdit(
          platform: params.platform,
          latestVersion: latest,
          minimumVersion: minimum,
          storeUrl: store,
        ),
      ),
      properties: {'platform': params.platform.value},
    );
  }
}
