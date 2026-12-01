import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/di/di.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() => AppErrorHandler.run(() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final appVersion = await sl<GetAppInfoUseCase>()(const NoParams()).then(
    (result) => result.fold((_) => null, (info) => info.version),
  );
  final productAnalytics = ProductAnalyticsProvider(
    DioProductAnalyticsSender(
      baseUrl: Env.api.url,
      platform: ClientHeadersProvider.clientPlatform,
      appVersion: appVersion,
    ),
  );
  WidgetsBinding.instance.addObserver(
    ProductAnalyticsFlusher(productAnalytics),
  );
  initializeCoreMonitoring(
    sl<Talker>(),
    enableAnalytics: Env.analytics.enabled,
    enableCrashlytics: Env.crashlytics.enabled,
    analyticsProviders: [productAnalytics],
  );

  unawaited(
    Analytics.track(const AnalyticsEvent(name: AnalyticsEventNames.appOpened)),
  );
  runApp(const App());
});
