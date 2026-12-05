import 'package:client_safety/src/common/config/di/client_safety_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientSafetyDependencies() async =>
    ClientSafetyPackageModule().init(GetItHelper(GetIt.instance));
