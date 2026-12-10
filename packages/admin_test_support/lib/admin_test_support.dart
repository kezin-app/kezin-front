/// Test-only seeded fakes of the Web Admin remote data sources. Tests import
/// a fake from `package:admin_test_support/src/<module>/...` and register the
/// whole set over the module containers with `registerAdminFakes`, or start
/// every module on them with `AdminFakeEnvironment` and pump a real screen
/// with `pumpAdminRoutes`.
library;

export 'src/admin_api/testing/fake_admin_api_error.dart';
export 'src/admin_fakes_registration.dart';
export 'src/testing/admin_fake_environment.dart';
export 'src/testing/admin_screen_pump.dart';
export 'src/testing/admin_test_router.dart';
export 'src/testing/fake_call_control.dart';
export 'src/testing/loading_button_expectations.dart';
export 'src/testing/shown_when.dart';
