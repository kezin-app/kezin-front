import 'package:client_profile/src/features/data_export/domain/repositories/data_export_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the signed download link in the system browser.
@Singleton(as: DataExportLauncher)
class UrlLauncherDataExportLauncher implements DataExportLauncher {
  const UrlLauncherDataExportLauncher();

  @override
  Future<bool> open(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}
