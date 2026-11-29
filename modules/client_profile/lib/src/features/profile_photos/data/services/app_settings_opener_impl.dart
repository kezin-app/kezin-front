import 'package:app_settings/app_settings.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AppSettingsOpener)
class AppSettingsOpenerImpl implements AppSettingsOpener {
  const AppSettingsOpenerImpl();

  @override
  Future<void> open() => AppSettings.openAppSettings();
}
