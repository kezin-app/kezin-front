import 'package:admin_moderation/src/common/config/di/admin_moderation_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureAdminModerationDependencies() async =>
    AdminModerationPackageModule().init(GetItHelper(GetIt.instance));
