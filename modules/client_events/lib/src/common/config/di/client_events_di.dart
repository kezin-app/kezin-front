import 'package:client_events/src/common/config/di/client_events_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientEventsDependencies() async =>
    ClientEventsPackageModule().init(GetItHelper(GetIt.instance));
