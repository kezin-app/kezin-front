import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';

PageRouteInfo<dynamic> adminRouteForSessionState(SessionState state) {
  if (state.staff != null) {
    return const MainNavigationRoute();
  }

  if (state.status.isInitial ||
      state.status.isLoading ||
      state.status.isError) {
    return const SplashRoute();
  }

  return const AdminAuthWrapperRoute();
}
