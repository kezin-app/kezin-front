import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// The language the operating system keeps for this app alone: on iOS,
/// Settings → Kezin → Language.
abstract class SystemAppLanguageDataSource {
  /// Whether the platform keeps a per-app language this app can read and
  /// write.
  bool get isSupported;

  /// The language code chosen for this app in the system settings; null when
  /// the app follows the device language.
  Future<String?> read();

  /// Sets the app's language in the system settings; null makes the app
  /// follow the device language again.
  Future<void> write(String? languageCode);
}

@Singleton(as: SystemAppLanguageDataSource)
class SystemAppLanguageDataSourceImpl implements SystemAppLanguageDataSource {
  static const _channel = MethodChannel('kezin/app_language');

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<String?> read() => _channel.invokeMethod<String>('read');

  @override
  Future<void> write(String? languageCode) =>
      _channel.invokeMethod<void>('write', languageCode);
}
