import 'package:client_plans/src/common/config/di/client_plans_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientPlansDependencies() async =>
    ClientPlansPackageModule().init(GetItHelper(GetIt.instance));
