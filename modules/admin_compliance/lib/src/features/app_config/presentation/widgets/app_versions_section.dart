import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/extensions/app_config_labels_x.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_config_section_heading.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_version_edit_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The latest and minimum app version of each platform (BRQ-01 S9, R15), with
/// the note that raising the minimum makes the update mandatory for older
/// installs. Super admin and admin edit a platform; the other roles read.
class AppVersionsSection extends StatelessWidget {
  const AppVersionsSection({super.key});

  Future<void> _edit(BuildContext context, AppConfig config) async {
    final bloc = context.read<AppVersionsBloc>();
    final saved = await AppVersionEditDialog.show(context, config: config);
    if (saved) bloc.add(const AppVersionsRefreshedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<AppVersionsBloc>().state;
    final format = ComplianceFormatter(l10n);
    final versions = state.versions;
    final failure = versions.items.isEmpty ? state.failure : null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.appVersionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          AppConfigSectionHeading(
            title: l10n.appVersionsTitle,
            ruleTitle: l10n.appVersionsMandatoryTitle,
            ruleMessage: l10n.appVersionsMandatoryMessage,
          ),
          if (failure != null)
            KezinBanner(
              tone: KezinBannerTone.error,
              title: l10n.complianceErrorTitle,
              message: failure.complianceMessage(l10n),
              primaryActionLabel: l10n.complianceRetry,
              onPrimaryAction: () => context.read<AppVersionsBloc>().add(
                const AppVersionsRefreshedEvent(),
              ),
            )
          else if (versions.items.isEmpty &&
              (state.status.isInitial || state.status.isLoading))
            KezinProgress(semanticLabel: l10n.complianceLoading),
          for (final config in versions.items)
            KezinCaseSection(
              title: config.platform.label(l10n),
              trailing: versions.canWrite
                  ? KezinButton(
                      label: l10n.appVersionEdit,
                      type: KezinButtonType.outlined,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.appVersionEditSemantics(
                        config.platform.label(l10n),
                      ),
                      onPressed: () => unawaited(_edit(context, config)),
                    )
                  : null,
              child: KezinCaseFacts(
                // Four facts stay in one row from 1024 px.
                minColumnWidth: 200,
                facts: [
                  KezinCaseFact(
                    label: l10n.appVersionLatest,
                    value: config.latestVersion,
                  ),
                  KezinCaseFact(
                    label: l10n.appVersionMinimum,
                    value: config.minimumVersion,
                  ),
                  KezinCaseFact(
                    label: l10n.appVersionStoreUrl,
                    value: config.storeUrl ?? l10n.complianceNone,
                  ),
                  KezinCaseFact(
                    label: l10n.appConfigUpdated,
                    value: format.dateTime(config.updatedAt),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
