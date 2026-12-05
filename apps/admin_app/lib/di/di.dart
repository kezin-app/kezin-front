import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_api/admin_api.dart';
import 'package:admin_app/di/di.config.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_users/admin_users.dart';
import 'package:core/core.dart'
    show ApiClientFactory, ApiRequestHeadersProvider, sl;
import 'package:core/di/injection.module.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CorePackageModule),
    ExternalModule(AdminApiPackageModule),
    ExternalModule(AdminAuthPackageModule),
    ExternalModule(AdminCompliancePackageModule),
    ExternalModule(AdminAnalyticsPackageModule),
    ExternalModule(AdminEventsPackageModule),
    ExternalModule(AdminModerationPackageModule),
    ExternalModule(AdminPlacesPackageModule),
    ExternalModule(AdminUsersPackageModule),
  ],
)
Future<void> configureDependencies() async {
  await sl.init(environment: AdminBackend.environment);
  sl<ApiClientFactory>().registerHeadersProvider(
    sl<ApiRequestHeadersProvider>(),
  );
}
