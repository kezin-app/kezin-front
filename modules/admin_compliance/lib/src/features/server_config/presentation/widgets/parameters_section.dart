import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/parameters/parameters_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/parameter_edit_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The tunable server parameters (BRQ-04 S1.5, A14): key, what it does, its
/// value and when it changed. The screen states that two-person,
/// gender-restricted and ambiguous-match events always stay in review (BRQ-13
/// R3). Super admin and admin change a value after a Dialog.
class ParametersSection extends StatelessWidget {
  const ParametersSection({super.key});

  Future<void> _edit(BuildContext context, ServerParameter parameter) async {
    final bloc = context.read<ParametersBloc>();
    final saved = await ParameterEditDialog.show(
      context,
      parameter: parameter,
    );
    if (saved) bloc.add(const ParametersRefreshedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ParametersBloc>();
    final state = context.watch<ParametersBloc>().state;
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isInitial || state.status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinBanner(
          title: l10n.parametersReviewTitle,
          message: l10n.parametersReviewMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.parametersTableLabel,
            child: KezinTable<ServerParameter>(
              rows: state.items,
              loading: loading,
              empty: KezinTableMessage(
                title: l10n.parametersEmptyTitle,
                description: l10n.parametersEmptyDescription,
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
                          bloc.add(const ParametersRefreshedEvent()),
                    ),
              header: KezinTableHeader(
                title: l10n.parametersTitle,
                description: state.canWrite
                    ? l10n.parametersDescription
                    : l10n.parametersDescriptionReadOnly,
                recordCount: failure == null ? state.totalItems : null,
              ),
              columns: [
                KezinTableColumn<ServerParameter>(
                  label: l10n.parametersColumnKey,
                  width: 264,
                  flex: 1,
                  cellBuilder: (context, row) => KezinTableCell.text(row.key),
                ),
                KezinTableColumn<ServerParameter>(
                  label: l10n.parametersColumnDescription,
                  width: 216,
                  flex: 1,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.description),
                ),
                KezinTableColumn<ServerParameter>(
                  label: l10n.parametersColumnValue,
                  width: 96,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    row.type == ParameterType.boolean
                        ? ((row.boolValue ?? false)
                              ? l10n.parameterOn
                              : l10n.parameterOff)
                        : format.count(row.intValue ?? 0),
                  ),
                ),
                KezinTableColumn<ServerParameter>(
                  label: l10n.appConfigUpdated,
                  width: 184,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateTime(row.updatedAt)),
                ),
                KezinTableColumn<ServerParameter>(
                  label: l10n.actionLogColumnActions,
                  width: 128,
                  cellBuilder: (context, row) => state.canWrite
                      ? KezinTableCell.actions([
                          KezinButton(
                            label: l10n.appVersionEdit,
                            type: KezinButtonType.text,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.parameterEditSemantics(row.key),
                            onPressed: () => unawaited(_edit(context, row)),
                          ),
                        ])
                      : const KezinTableCell.text(''),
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
                      onChanged: (index) =>
                          bloc.add(ParametersPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
