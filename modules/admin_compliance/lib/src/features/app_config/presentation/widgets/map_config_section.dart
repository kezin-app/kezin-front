import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/map_config/map_config_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_config_section_heading.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/map_config_form.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The OpenStreetMap configuration (BRQ-14 S3 step 4, R7, A8): tile URL
/// template, attribution, zoom and default centre. Super admin and admin
/// change it; the other roles read.
class MapConfigSection extends StatelessWidget {
  const MapConfigSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<MapConfigBloc>().state;
    final view = state.view;
    final failure = view == null ? state.failure : null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.mapConfigTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          AppConfigSectionHeading(
            title: l10n.mapConfigTitle,
            ruleTitle: l10n.mapConfigRulesTitle,
            ruleMessage: l10n.mapConfigRulesMessage,
          ),
          if (failure != null)
            KezinBanner(
              tone: KezinBannerTone.error,
              title: l10n.complianceErrorTitle,
              message: failure.complianceMessage(l10n),
              primaryActionLabel: l10n.complianceRetry,
              onPrimaryAction: () => context.read<MapConfigBloc>().add(
                const MapConfigRefreshedEvent(),
              ),
            )
          else if (view == null)
            KezinProgress(semanticLabel: l10n.complianceLoading)
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: KezinSize.fieldMaxWidth,
                ),
                child: MapConfigForm(
                  key: ValueKey(view.config.updatedAt),
                  view: view,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
