import 'package:admin_api/src/config/di/admin_api_di.module.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [ApiRequestHeadersProvider],
)
Future<void> configureAdminApiDependencies() async =>
    AdminApiPackageModule().init(GetItHelper(GetIt.instance));
