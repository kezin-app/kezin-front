import 'dart:io';

import 'brand_files.dart';
import 'outputs.dart';

/// The placeholder of the app name in a permission text.
const _namePlaceholder = '{appName}';

/// The order of the keys is the order of the lines in `InfoPlist.strings`.
const _permissionKeys = [
  'NSCalendarsUsageDescription',
  'NSCalendarsWriteOnlyAccessUsageDescription',
  'NSCameraUsageDescription',
  'NSLocationAlwaysAndWhenInUseUsageDescription',
  'NSLocationWhenInUseUsageDescription',
  'NSPhotoLibraryUsageDescription',
];

const _calendarEn =
    '{appName} adds an event you join to your calendar only when you tap '
    '"Add to calendar". {appName} does not read your calendar.';
const _calendarKk =
    '{appName} сіз қосылған кездесуді күнтізбеңізге тек «Күнтізбеге қосу» '
    'түймесін басқанда ғана қосады. {appName} күнтізбеңізді оқымайды.';
const _calendarRu =
    '{appName} добавляет встречу, к которой вы присоединились, в ваш '
    'календарь только когда вы нажимаете «Добавить в календарь». {appName} не '
    'читает ваш календарь.';

/// The permission prompts per language. `en` is also the base text of
/// `Info.plist`. Each takes the app name from the brand file.
const _texts = <String, Map<String, String>>{
  'en': {
    'NSCalendarsUsageDescription': _calendarEn,
    'NSCalendarsWriteOnlyAccessUsageDescription': _calendarEn,
    'NSCameraUsageDescription':
        '{appName} uses the camera only to scan the QR code of an event you '
        'came to. Nothing is recorded or stored.',
    'NSLocationAlwaysAndWhenInUseUsageDescription':
        '{appName} uses your approximate location only while the app is '
        'open, to put the events closest to you first. It stays on your phone '
        'and is not stored.',
    'NSLocationWhenInUseUsageDescription':
        '{appName} uses your approximate location only to put the events '
        'closest to you first. It stays on your phone and is not stored.',
    'NSPhotoLibraryUsageDescription':
        '{appName} lets you choose photos from your library for your profile, '
        'for events and for reports. Only the photos you choose are uploaded.',
  },
  'kk': {
    'NSCalendarsUsageDescription': _calendarKk,
    'NSCalendarsWriteOnlyAccessUsageDescription': _calendarKk,
    'NSCameraUsageDescription':
        '{appName} камераны тек өзіңіз келген кездесудің QR кодын сканерлеу '
        'үшін ғана пайдаланады. Ештеңе жазылмайды және сақталмайды.',
    'NSLocationAlwaysAndWhenInUseUsageDescription':
        '{appName} шамамен орналасқан жеріңізді тек қолданба ашық тұрғанда, '
        'өзіңізге ең жақын кездесулерді бірінші көрсету үшін ғана пайдаланады. '
        'Ол телефоныңызда қалады және сақталмайды.',
    'NSLocationWhenInUseUsageDescription':
        '{appName} шамамен орналасқан жеріңізді тек өзіңізге ең жақын '
        'кездесулерді бірінші көрсету үшін ғана пайдаланады. Ол телефоныңызда '
        'қалады және сақталмайды.',
    'NSPhotoLibraryUsageDescription':
        '{appName} профиль, кездесулер және шағымдар үшін кітапханаңыздан '
        'фото таңдауға мүмкіндік береді. Тек өзіңіз таңдаған фотолар '
        'жүктеледі.',
  },
  'ru': {
    'NSCalendarsUsageDescription': _calendarRu,
    'NSCalendarsWriteOnlyAccessUsageDescription': _calendarRu,
    'NSCameraUsageDescription':
        '{appName} использует камеру только для сканирования QR-кода '
        'встречи, на которую вы пришли. Ничего не записывается и не '
        'сохраняется.',
    'NSLocationAlwaysAndWhenInUseUsageDescription':
        '{appName} использует ваше примерное местоположение только пока '
        'приложение открыто, чтобы показать ближайшие к вам встречи первыми. '
        'Оно остаётся на вашем телефоне и не сохраняется.',
    'NSLocationWhenInUseUsageDescription':
        '{appName} использует ваше примерное местоположение только чтобы '
        'показать ближайшие к вам встречи первыми. Оно остаётся на вашем '
        'телефоне и не сохраняется.',
    'NSPhotoLibraryUsageDescription':
        '{appName} позволяет выбрать фото из вашей библиотеки для профиля, '
        'встреч и жалоб. Загружаются только выбранные вами фото.',
  },
};

const _infoPlistPath = 'apps/client_app/ios/Runner/Info.plist';

String _text(String language, String key, String appName) {
  final template = _texts[language]?[key];
  if (template == null) {
    throw ConfigException('No $language permission text for $key.');
  }
  return template.replaceAll(_namePlaceholder, appName);
}

String _stringsLine(String language, String key, String appName) =>
    '"$key" = "${_stringsEscape(_text(language, key, appName))}";';

/// Writes the permission prompts: the base texts in `Info.plist` (patched in
/// place) and one `InfoPlist.strings` per language.
List<Output> iosPermissionOutputs(Directory root, List<BrandFile> brands) {
  final appName = brands.firstWhere(
    (brand) => brand.flavor == sharedFlavor,
  )['BRAND_APP_NAME'];
  var plist = readSource(root, _infoPlistPath);
  for (final key in _permissionKeys) {
    plist = patch(
      plist,
      RegExp('(<key>$key</key>\\s*<string>)[^<]*(</string>)'),
      (match) =>
          '${match.group(1)}${_xmlEscape(_text('en', key, appName))}'
          '${match.group(2)}',
      path: _infoPlistPath,
      what: 'the $key entry',
    );
  }
  return [
    TextOutput(_infoPlistPath, plist),
    for (final language in _texts.keys)
      TextOutput(
        'apps/client_app/ios/Runner/$language.lproj/InfoPlist.strings',
        _stringsFile(language, appName),
      ),
  ];
}

String _stringsFile(String language, String appName) {
  final lines = [
    for (final key in _permissionKeys) _stringsLine(language, key, appName),
  ];
  return '${lines.join('\n')}\n';
}

String _xmlEscape(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

String _stringsEscape(String value) =>
    value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
