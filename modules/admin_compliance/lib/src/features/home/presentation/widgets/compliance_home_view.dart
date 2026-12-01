import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/home/presentation/blocs/compliance_home/compliance_home_bloc.dart';
import 'package:admin_compliance/src/features/home/presentation/extensions/compliance_entry_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The compliance section's start: one card per screen the role sees. The
/// section is read-only for the roles that cannot change what it holds; the
/// server stays the authority on access.
class ComplianceHomeView extends StatelessWidget {
  const ComplianceHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    return BlocBuilder<ComplianceHomeBloc, ComplianceHomeState>(
      builder: (context, state) {
        if (state.status.isError) {
          return const Center(child: AdminNotAvailableState());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(KezinSpacing.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.complianceHomeTitle,
                  style: text.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                l10n.complianceHomeDescription,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (state.status.isSuccess && state.entries.isEmpty)
                KezinStateView(
                  title: l10n.complianceHomeEmptyTitle,
                  description: l10n.complianceHomeEmptyDescription,
                ),
              Wrap(
                spacing: KezinSpacing.spacing16,
                runSpacing: KezinSpacing.spacing16,
                children: [
                  for (final entry in state.entries)
                    SizedBox(
                      width: 360,
                      child: KezinCard(
                        title: entry.title(l10n),
                        body: Text(entry.description(l10n)),
                        semanticLabel: l10n.complianceHomeOpenSemantics(
                          entry.title(l10n),
                        ),
                        onTap: () => context.router.push(entry.route),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
