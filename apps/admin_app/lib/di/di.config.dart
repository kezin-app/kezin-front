// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:admin_analytics/admin_analytics.dart' as _i592;
import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_app/src/common/config/network/admin_accept_language_headers_provider.dart'
    as _i596;
import 'package:admin_app/src/common/data/web_push/browser_staff_web_push_gateway.dart'
    as _i804;
import 'package:admin_auth/admin_auth.dart' as _i243;
import 'package:admin_compliance/admin_compliance.dart' as _i948;
import 'package:admin_events/admin_events.dart' as _i196;
import 'package:admin_moderation/admin_moderation.dart' as _i1066;
import 'package:admin_places/admin_places.dart' as _i685;
import 'package:admin_users/admin_users.dart' as _i736;
import 'package:core/core.dart' as _i494;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i494.CorePackageModule().init(gh);
    await _i35.AdminApiPackageModule().init(gh);
    await _i243.AdminAuthPackageModule().init(gh);
    await _i948.AdminCompliancePackageModule().init(gh);
    await _i592.AdminAnalyticsPackageModule().init(gh);
    await _i196.AdminEventsPackageModule().init(gh);
    await _i1066.AdminModerationPackageModule().init(gh);
    await _i685.AdminPlacesPackageModule().init(gh);
    await _i736.AdminUsersPackageModule().init(gh);
    gh.lazySingleton<_i1066.StaffWebPushGateway>(
      () => _i804.BrowserStaffWebPushGateway(),
    );
    gh.lazySingleton<_i494.ApiRequestHeadersProvider>(
      () => _i596.AdminAcceptLanguageHeadersProvider(),
    );
    return this;
  }
}
