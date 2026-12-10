import 'dart:async';

import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/widgets/compliance_back_button.dart';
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
    final loading = state.status.isLoading;
    return Padding(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          const ComplianceBackButton(),
          Expanded(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.legalTableLabel,
              child: KezinTable<LegalDocumentVersion>(
                rows: state.items,
                loading: loading && !state.refreshing,
                onRowTap: (row) => unawaited(
                  context.router.push(
                    AdminLegalDocumentRoute(versionId: row.versionId),
                  ),
                ),
                empty: KezinTableMessage(
                  title: state.filter.isActive
                      ? l10n.legalEmptyFilteredTitle
                      : l10n.legalEmptyTitle,
                  description: state.filter.isActive
                      ? l10n.actionLogEmptyFilteredDescription
                      : l10n.legalEmptyDescription,
                ),
                error: failure == null
                    ? null
                    : KezinTableMessage(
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
                header: KezinTableHeader(
                  title: l10n.legalTitle,
                  description: state.canWrite
                      ? l10n.legalDescription
                      : l10n.legalDescriptionReadOnly,
                  recordCount: failure == null ? state.totalItems : null,
                  actions: [
                    KezinButton(
                      label: l10n.complianceRefresh,
                      type: KezinButtonType.text,
                      loading: loading && state.refreshing,
                      onPressed: loading
                          ? null
                          : () => bloc.add(const LegalVersionsRefreshedEvent()),
                    ),
                    if (state.canWrite)
                      KezinButton(
                        label: l10n.legalNewVersion,
                        expand: false,
                        onPressed: () => unawaited(_create(context)),
                      ),
                  ],
                  filters: [
                    KezinSelectField<LegalDocumentType>(
                      label: l10n.legalFilterType,
                      value: state.filter.type,
                      clearable: true,
                      options: [
                        for (final type in LegalDocumentType.values)
                          KezinSelectOption(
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
                    KezinSelectField<LegalDocumentStatus>(
                      label: l10n.legalFilterStatus,
                      value: state.filter.status,
                      clearable: true,
                      options: [
                        for (final status in LegalDocumentStatus.values)
                          KezinSelectOption(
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
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnType,
                    width: 232,
                    flex: 1,
                    cellBuilder: (context, row) =>
                        KezinTableCell.text(row.type.label(l10n)),
                  ),
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnVersion,
                    width: 112,
                    cellBuilder: (context, row) =>
                        KezinTableCell.text(row.version),
                  ),
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnState,
                    width: 160,
                    cellBuilder: (context, row) => KezinTableCell.status(
                      KezinStatusLabel(
                        label: row.status.label(l10n),
                        tone: row.status.tone,
                      ),
                    ),
                  ),
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnEffective,
                    width: 168,
                    cellBuilder: (context, row) => KezinTableCell.text(
                      format.dateTimeOr(row.effectiveAt, l10n.complianceNone),
                    ),
                  ),
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnConsent,
                    width: 168,
                    cellBuilder: (context, row) => KezinTableCell.text(
                      row.requiresReconsent
                          ? l10n.legalConsentAsked
                          : l10n.legalConsentNotAsked,
                    ),
                  ),
                  KezinTableColumn<LegalDocumentVersion>(
                    label: l10n.legalColumnLanguages,
                    width: 144,
                    cellBuilder: (context, row) => KezinTableCell.text(
                      [
                        for (final language in LegalLanguage.values)
                          if (row.languages.contains(language)) language.code,
                      ].join(' '),
                    ),
                  ),
                ],
                pagination: state.totalPages <= 1
                    ? null
                    : KezinDesktopPagination(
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
      ),
    );
  }
}
