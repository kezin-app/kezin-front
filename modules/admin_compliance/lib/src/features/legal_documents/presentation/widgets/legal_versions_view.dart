import 'dart:async';

import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_versions/legal_versions_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_version_create_dialog.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// Every version of every legal document, drafts included (BRQ-14 4.6, 4.7):
/// type, version, state, effective date and whether users are asked for new
/// consent. Super admin and admin create a draft; the other roles read.
class LegalVersionsView extends StatelessWidget {
  const LegalVersionsView({super.key});

  Future<void> _create(BuildContext context) async {
    final created = await LegalVersionCreateDialog.show(context);
    if (created != null && context.mounted) {
      unawaited(
        context.router.push(
          AdminLegalDocumentRoute(versionId: created.version.versionId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<LegalVersionsBloc>();
    final state = context.watch<LegalVersionsBloc>().state;
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isInitial || state.status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        AdminPageHeader(
          onBack: () => context.router.maybePop(),
          title: l10n.legalTitle,
          description: state.canWrite
              ? l10n.legalDescription
              : l10n.legalDescriptionReadOnly,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            DsButton(
              label: l10n.complianceRefresh,
              type: DsButtonType.text,
              loading: loading && state.refreshing,
              onPressed: loading
                  ? null
                  : () => bloc.add(const LegalVersionsRefreshedEvent()),
            ),
            if (state.canWrite)
              DsButton(
                label: l10n.legalNewVersion,
                expand: false,
                onPressed: () => unawaited(_create(context)),
              ),
          ],
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.legalTableLabel,
            child: DsTable<LegalDocumentVersion>(
              rows: state.items,
              loading: loading && !state.refreshing,
              onRowTap: (row) => unawaited(
                context.router.push(
                  AdminLegalDocumentRoute(versionId: row.versionId),
                ),
              ),
              empty: DsTableMessage(
                title: state.filter.isActive
                    ? l10n.legalEmptyFilteredTitle
                    : l10n.legalEmptyTitle,
                description: state.filter.isActive
                    ? l10n.actionLogEmptyFilteredDescription
                    : l10n.legalEmptyDescription,
              ),
              error: failure == null
                  ? null
                  : DsTableMessage(
                      title: offline
                          ? l10n.complianceOfflineTitle
                          : l10n.complianceErrorTitle,
                      description: offline
                          ? l10n.complianceOfflineDescription
                          : failure.complianceMessage(l10n),
                      actionLabel: l10n.complianceRetry,
                      onAction: () =>
                          bloc.add(const LegalVersionsRefreshedEvent()),
                    ),
              header: DsTableHeader(
                filters: [
                  DsSelectField<LegalDocumentType>(
                    label: l10n.legalFilterType,
                    placeholder: l10n.incidentsFilterAll,
                    value: state.filter.type,
                    clearable: true,
                    options: [
                      for (final type in LegalDocumentType.values)
                        DsSelectOption(
                          value: type,
                          label: type.label(l10n),
                        ),
                    ],
                    onChanged: (type) => bloc.add(
                      LegalVersionsFilterChangedEvent(
                        LegalVersionFilter(
                          type: type,
                          status: state.filter.status,
                        ),
                      ),
                    ),
                  ),
                  DsSelectField<LegalDocumentStatus>(
                    label: l10n.legalFilterStatus,
                    placeholder: l10n.incidentsFilterAll,
                    value: state.filter.status,
                    clearable: true,
                    options: [
                      for (final status in LegalDocumentStatus.values)
                        DsSelectOption(
                          value: status,
                          label: status.label(l10n),
                        ),
                    ],
                    onChanged: (status) => bloc.add(
                      LegalVersionsFilterChangedEvent(
                        LegalVersionFilter(
                          type: state.filter.type,
                          status: status,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              columns: [
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnType,
                  width: 216,
                  flex: 1,
                  cellBuilder: (context, row) =>
                      DsTableCell.text(row.type.label(l10n)),
                ),
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnVersion,
                  width: 88,
                  cellBuilder: (context, row) => DsTableCell.text(row.version),
                ),
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnState,
                  width: 160,
                  cellBuilder: (context, row) => DsTableCell.status(
                    DsStatusLabel(
                      label: row.status.label(l10n),
                      tone: row.status.tone,
                    ),
                  ),
                ),
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnEffective,
                  width: 184,
                  cellBuilder: (context, row) => DsTableCell.text(
                    format.dateTimeOr(row.effectiveAt, l10n.complianceNone),
                  ),
                ),
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnConsent,
                  width: 184,
                  cellBuilder: (context, row) => DsTableCell.text(
                    row.requiresReconsent
                        ? l10n.legalConsentAsked
                        : l10n.legalConsentNotAsked,
                  ),
                ),
                DsTableColumn<LegalDocumentVersion>(
                  label: l10n.legalColumnLanguages,
                  width: 120,
                  cellBuilder: (context, row) => DsTableCell.text(
                    [
                      for (final language in LegalLanguage.values)
                        if (row.languages.contains(language)) language.code,
                    ].join(' '),
                  ),
                ),
              ],
              pagination: state.totalPages <= 1
                  ? null
                  : DsDesktopPagination(
                      currentIndex: (state.page - 1).clamp(
                        0,
                        state.totalPages - 1,
                      ),
                      pageCount: state.totalPages,
                      rangeLabel: l10n.compliancePagination(
                        state.page,
                        state.totalPages,
                      ),
                      onChanged: (index) => bloc.add(
                        LegalVersionsPageChangedEvent(index + 1),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
