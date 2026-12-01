import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Changes the tile URL template, attribution, zoom or default centre of the
/// map (BRQ-14 S3 step 4, R7, AC7, AC8; BRQ-13 R6). Super admin and admin
/// only. As the server would, it refuses before any request a template
/// without `{z}`, `{x}` or `{y}` or with any other placeholder, which could
/// carry a user identifier (`APP_CONFIG_TILE_URL_INVALID`), and an
/// attribution without «© OpenStreetMap contributors»
/// (`APP_CONFIG_ATTRIBUTION_REQUIRED`); a zoom outside 0 to 22, a minimum
/// zoom above the maximum, a centre outside the globe or an attribution
/// address that is not a web address is `VALIDATION_ERROR`.
@lazySingleton
class UpdateMapConfigUseCase extends UseCase<MapConfig, MapConfig> {
  UpdateMapConfigUseCase(this._repository, this._session);

  static final _placeholder = RegExp(r'\{([^{}]*)\}');

  final AppConfigRepository _repository;
  final AdminStaffSessionContract _session;

  /// Whether [template] is a usable tile URL template.
  static bool isValidTemplate(String template) {
    if (template.isEmpty ||
        template.length > AppConfigRules.tileUrlMaxLength ||
        !AppConfigRules.isHttpUrl(
          template.replaceAll(_placeholder, 'p'),
        )) {
      return false;
    }
    final names = {
      for (final match in _placeholder.allMatches(template))
        match.group(1) ?? '',
    };
    return names.containsAll(const {'z', 'x', 'y'}) &&
        AppConfigRules.allowedPlaceholders.containsAll(names) &&
        !template.replaceAll(_placeholder, '').contains(RegExp('[{}]'));
  }

  @override
  FutureEither<MapConfig> call(MapConfig params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final template = params.tileUrlTemplate.trim();
    final attribution = params.attributionText.trim();
    final attributionUrl = params.attributionUrl.trim();
    if (!isValidTemplate(template)) {
      return Left(
        LogFilterRules.unprocessable(source, 'APP_CONFIG_TILE_URL_INVALID'),
      );
    }
    if (!attribution.contains(AppConfigRules.requiredAttribution)) {
      return Left(
        LogFilterRules.unprocessable(
          source,
          'APP_CONFIG_ATTRIBUTION_REQUIRED',
        ),
      );
    }
    if (attribution.length > AppConfigRules.attributionMaxLength ||
        attributionUrl.length > AppConfigRules.urlMaxLength ||
        !AppConfigRules.isHttpUrl(attributionUrl) ||
        params.minZoom < AppConfigRules.zoomMin ||
        params.maxZoom > AppConfigRules.zoomMax ||
        params.minZoom > params.maxZoom ||
        params.centerLat < -90 ||
        params.centerLat > 90 ||
        params.centerLng < -180 ||
        params.centerLng > 180) {
      return Left(LogFilterRules.invalid(source));
    }
    return trackComplianceResult(
      'update_map_config',
      await _repository.updateMapConfig(
        MapConfig(
          tileUrlTemplate: template,
          attributionText: attribution,
          attributionUrl: attributionUrl,
          minZoom: params.minZoom,
          maxZoom: params.maxZoom,
          centerLat: params.centerLat,
          centerLng: params.centerLng,
        ),
      ),
    );
  }
}
