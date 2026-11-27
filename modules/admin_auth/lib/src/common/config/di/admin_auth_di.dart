import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [AdminApi, StaffAccessTokenStore],
)
Future<void> configureAdminAuthDependencies() async {}
