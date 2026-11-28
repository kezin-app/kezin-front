import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [AdminApi],
)
Future<void> configureAdminModerationDependencies() async {}
