import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'client_safety_di.module.dart';

@InjectableInit.microPackage()
Future<void> configureClientSafetyDependencies() async =>
    ClientSafetyPackageModule().init(GetItHelper(GetIt.instance));
