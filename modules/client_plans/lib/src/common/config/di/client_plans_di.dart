import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'client_plans_di.module.dart';

@InjectableInit.microPackage()
Future<void> configureClientPlansDependencies() async =>
    ClientPlansPackageModule().init(GetItHelper(GetIt.instance));
