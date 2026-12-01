import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/widgets/compliance_back_button.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/map_config/map_config_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_versions_section.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/map_config_section.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The app configuration page: the app versions and the map configuration
/// one under the other. A `403` on both is the "not available" state; a
/// failure of one part stays in its section.
class AppConfigView extends StatelessWidget {
  const AppConfigView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final versions = context.watch<AppVersionsBloc>().state;
    final map = context.watch<MapConfigBloc>().state;
    final forbidden =
        (versions.failure?.isForbidden ?? false) &&
        (map.failure?.isForbidden ?? false);
    if (forbidden) return const Center(child: AdminNotAvailableState());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          const ComplianceBackButton(),
          Semantics(
            header: true,
            child: Text(
              l10n.appConfigTitle,
              style: context.kezinText.headlineSmall,
            ),
          ),
          const AppVersionsSection(),
          const MapConfigSection(),
        ],
      ),
    );
  }
}
