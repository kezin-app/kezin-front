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
      spacing: KezinSpacing.spacing24,
      children: [
        KezinBanner(
          title: l10n.calendarAppliesTitle,
          message: l10n.calendarAppliesMessage,
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.calendarTableLabel,
            child: KezinTable<CalendarDay>(
              rows: state.items,
              loading: loading,
              empty: KezinTableMessage(
                title: l10n.calendarEmptyTitle,
                description: l10n.calendarEmptyDescription,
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
                      onAction: () => bloc.add(const CalendarRefreshedEvent()),
                    ),
              header: KezinTableHeader(
                title: l10n.calendarTitle,
                description: l10n.calendarDescription,
                recordCount: failure == null ? state.totalItems : null,
                actions: [
                  if (state.canWrite)
                    KezinButton(
                      label: l10n.calendarMarkDay,
                      size: KezinButtonSize.small,
                      expand: false,
                      onPressed: () => unawaited(_mark(context, null)),
                    ),
                ],
              ),
              columns: [
                KezinTableColumn<CalendarDay>(
                  label: l10n.calendarColumnDay,
                  width: 152,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.date(row.day)),
                ),
                KezinTableColumn<CalendarDay>(
                  label: l10n.calendarColumnState,
                  width: 192,
                  cellBuilder: (context, row) => KezinTableCell.status(
                    KezinStatusLabel(
                      label: row.isWorkingDay
                          ? l10n.calendarWorking
                          : l10n.calendarNonWorking,
                      tone: row.isWorkingDay
                          ? KezinStatusTone.success
                          : KezinStatusTone.neutral,
                    ),
                  ),
                ),
                KezinTableColumn<CalendarDay>(
                  label: l10n.calendarColumnNote,
                  width: 224,
                  flex: 1,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.note ?? l10n.complianceNone),
                ),
                KezinTableColumn<CalendarDay>(
                  label: l10n.appConfigUpdated,
                  width: 184,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateTime(row.updatedAt)),
                ),
                KezinTableColumn<CalendarDay>(
                  label: l10n.actionLogColumnActions,
                  width: 128,
                  cellBuilder: (context, row) => state.canWrite
                      ? KezinTableCell.actions([
                          KezinButton(
                            label: l10n.appVersionEdit,
                            type: KezinButtonType.text,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.calendarEditSemantics(
                              format.date(row.day),
                            ),
                            onPressed: () => unawaited(_mark(context, row)),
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
                          bloc.add(CalendarPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
