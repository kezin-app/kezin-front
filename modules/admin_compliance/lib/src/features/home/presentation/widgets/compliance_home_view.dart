import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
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
              if (state.entries.isNotEmpty)
                ComplianceEntryGrid(entries: state.entries),
            ],
          ),
        );
      },
    );
  }
}

/// The cards of the section in equal columns over the whole page width:
/// three from 840, else two. The cards of one row share its height.
class ComplianceEntryGrid extends StatelessWidget {
  const ComplianceEntryGrid({required this.entries, super.key});

  final List<ComplianceEntry> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= KezinSize.breakpointExpanded
          ? 3
          : 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          for (var start = 0; start < entries.length; start += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing16,
                children: [
                  for (var i = start; i < start + columns; i++)
                    Expanded(
                      child: i < entries.length
                          ? ComplianceEntryCard(entry: entries[i])
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// One screen of the section: its name, what it holds and an arrow that
/// says the card opens it. The whole card is the button.
class ComplianceEntryCard extends StatelessWidget {
  const ComplianceEntryCard({required this.entry, super.key});

  final ComplianceEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    return KezinCard(
      appearance: KezinContainerAppearance.outlined,
      semanticLabel: l10n.complianceHomeOpenSemantics(entry.title(l10n)),
      onTap: () => context.router.push(entry.route),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing8,
              children: [
                Text(entry.title(l10n), style: context.kezinText.titleMedium),
                Text(
                  entry.description(l10n),
                  style: context.kezinText.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          KezinIcon(KezinIcons.arrowForward, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
