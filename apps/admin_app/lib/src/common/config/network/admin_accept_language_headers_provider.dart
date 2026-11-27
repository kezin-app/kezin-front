import 'dart:ui';

import 'package:admin_app/src/common/config/localization/app_localization_config.dart';
import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Sends the system language as `Accept-Language` on every API call: the UI
/// follows the system locale, so the server answers in the same language
/// (en / ru / kk; any other language falls back to en).
@LazySingleton(as: ApiRequestHeadersProvider)
class AdminAcceptLanguageHeadersProvider implements ApiRequestHeadersProvider {
  AdminAcceptLanguageHeadersProvider()
    : this.withSystemLocale(() => PlatformDispatcher.instance.locale);

  @visibleForTesting
  AdminAcceptLanguageHeadersProvider.withSystemLocale(this._systemLocale);

  final Locale Function() _systemLocale;

  static const _headerName = 'Accept-Language';

  @override
  Future<Map<String, dynamic>> headers() async => {
    _headerName: resolveSupportedLocale(
      _systemLocale(),
      AppLocalizationConfig.supportedLocales,
      fallback: AppLocalizationConfig.defaultLocale,
    ).languageCode,
  };
}
