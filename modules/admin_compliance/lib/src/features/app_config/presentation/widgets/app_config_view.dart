import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_versions_section.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The app versions page. A `403` is the "not available" state; any other
/// failure stays in the section.
class AppConfigView extends StatelessWidget {
  const AppConfigView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final versions = context.watch<AppVersionsBloc>().state;
    final forbidden = versions.failure?.isForbidden ?? false;
    if (forbidden) return const Center(child: AdminNotAvailableState());
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          KezinAdminPageHeader(
            onBack: () => context.router.maybePop(),
            title: l10n.appVersionsTitle,
          ),
          const AppVersionsSection(),
        ],
      ),
    );
  }
}
