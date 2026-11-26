import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/di/di.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() => AppErrorHandler.run(() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  initializeCoreMonitoring(
    sl<Talker>(),
    enableAnalytics: Env.analytics.enabled,
    enableCrashlytics: Env.crashlytics.enabled,
  );

  unawaited(
    Analytics.track(const AnalyticsEvent(name: AnalyticsEventNames.appOpened)),
  );
  runApp(const App());
});
