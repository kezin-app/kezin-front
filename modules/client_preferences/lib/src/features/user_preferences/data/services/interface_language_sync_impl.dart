import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/api/kezin_settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: InterfaceLanguageSync)
class InterfaceLanguageSyncImpl implements InterfaceLanguageSync {
  InterfaceLanguageSyncImpl(this._remote);

  final SettingsRemoteDataSource _remote;

  @override
  Future<void> push(String? languageCode) async {
    await _remote.updateSettings(
      UserSettingsUpdateRequest(
        interfaceLanguage: switch (languageCode) {
          'ru' => UserInterfaceLanguage.ru,
          'kk' => UserInterfaceLanguage.kk,
          'en' => UserInterfaceLanguage.en,
          _ => UserInterfaceLanguage.system,
        },
      ),
    );
  }
}
