import 'package:client_attendance/src/common/config/di/client_attendance_di.module.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
Future<void> configureClientAttendanceDependencies() async =>
    ClientAttendancePackageModule().init(GetItHelper(GetIt.instance));
