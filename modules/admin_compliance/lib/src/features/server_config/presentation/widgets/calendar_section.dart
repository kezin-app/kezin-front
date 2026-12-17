import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/calendar/calendar_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/calendar_day_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The working-day calendar (BRQ-13 R2, AC2): the days that override
/// Monday to Friday, holidays and transferred working days. The screen states
/// that a change applies to deadlines computed after it and that stored
/// deadlines are not recomputed. Super admin and admin mark a day.
class CalendarSection extends StatelessWidget {
  const CalendarSection({super.key});

  Future<void> _mark(BuildContext context, CalendarDay? day) async {
    final bloc = context.read<CalendarBloc>();
    final saved = await CalendarDayDialog.show(context, day: day);
    if (saved) bloc.add(const CalendarRefreshedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<CalendarBloc>();
    final state = context.watch<CalendarBloc>().state;
    final format = ComplianceFormatter(l10n);
    final failure = state.items.isEmpty ? state.failure : null;
    final offline = failure is NoConnectionFailure;
    final loading = state.status.isInitial || state.status.isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        DsBanner(
          title: l10n.calendarAppliesTitle,
          message: l10n.calendarAppliesMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.calendarTableLabel,
            child: DsTable<CalendarDay>(
              rows: state.items,
              loading: loading,
              empty: DsTableMessage(
                title: l10n.calendarEmptyTitle,
                description: l10n.calendarEmptyDescription,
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
                      onAction: () => bloc.add(const CalendarRefreshedEvent()),
                    ),
              header: DsTableHeader(
                title: l10n.calendarTitle,
                description: l10n.calendarDescription,
                recordCount: failure == null ? state.totalItems : null,
                actions: [
                  if (state.canWrite)
                    DsButton(
                      label: l10n.calendarMarkDay,
                      size: DsButtonSize.small,
                      expand: false,
                      onPressed: () => unawaited(_mark(context, null)),
                    ),
                ],
              ),
              columns: [
                DsTableColumn<CalendarDay>(
                  label: l10n.calendarColumnDay,
                  width: 152,
                  cellBuilder: (context, row) =>
                      DsTableCell.text(format.date(row.day)),
                ),
                DsTableColumn<CalendarDay>(
                  label: l10n.calendarColumnState,
                  width: 192,
                  cellBuilder: (context, row) => DsTableCell.status(
                    DsStatusLabel(
                      label: row.isWorkingDay
                          ? l10n.calendarWorking
                          : l10n.calendarNonWorking,
                      tone: row.isWorkingDay
                          ? DsStatusTone.success
                          : DsStatusTone.neutral,
                    ),
                  ),
                ),
                DsTableColumn<CalendarDay>(
                  label: l10n.calendarColumnNote,
                  width: 224,
                  flex: 1,
                  cellBuilder: (context, row) =>
                      DsTableCell.text(row.note ?? l10n.complianceNone),
                ),
                DsTableColumn<CalendarDay>(
                  label: l10n.appConfigUpdated,
                  width: 184,
                  cellBuilder: (context, row) =>
                      DsTableCell.text(format.dateTime(row.updatedAt)),
                ),
                DsTableColumn<CalendarDay>(
                  label: l10n.actionLogColumnActions,
                  width: 128,
                  cellBuilder: (context, row) => state.canWrite
                      ? DsTableCell.actions([
                          DsButton(
                            label: l10n.appVersionEdit,
                            type: DsButtonType.text,
                            size: DsButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.calendarEditSemantics(
                              format.date(row.day),
                            ),
                            onPressed: () => unawaited(_mark(context, row)),
                          ),
                        ])
                      : const DsTableCell.text(''),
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
                      onChanged: (index) =>
                          bloc.add(CalendarPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
