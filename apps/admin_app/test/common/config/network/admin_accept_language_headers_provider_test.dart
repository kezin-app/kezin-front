import 'package:admin_app/src/common/config/network/admin_accept_language_headers_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<Object?> header(Locale locale) async =>
      (await AdminAcceptLanguageHeadersProvider.withSystemLocale(
        () => locale,
      ).headers())['Accept-Language'];

  test('sends a supported system language', () async {
    expect(await header(const Locale('ru', 'KZ')), 'ru');
    expect(await header(const Locale('kk')), 'kk');
    expect(await header(const Locale('en', 'US')), 'en');
  });

  test('falls back to English for another language', () async {
    expect(await header(const Locale('de')), 'en');
  });
}
