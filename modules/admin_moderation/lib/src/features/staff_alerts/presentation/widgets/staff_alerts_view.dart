import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_section_header.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alert_read/staff_alert_read_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts/staff_alerts_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/extensions/staff_alert_formatter.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/extensions/staff_alert_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The staff alerts (BRQ-13 A2, A13, A14, A17; AC3, AC13): newest first with
/// type, time and a link to the queue item, the user counter or the
/// incident. Opening an alert marks it read. A link to a section the role
/// cannot open, or to a screen that is not built yet, is not shown.
class StaffAlertsView extends StatelessWidget {
  const StaffAlertsView({this.notice, super.key});

  /// A banner between the header and the filters, with its own gap below
  /// (it may draw nothing); null shows none.
  final Widget? notice;

  /// What opening [alert] opens, or null when it shows no link: the role
  /// cannot open it (the use case left no link) or it has no object.
  static String? _target(StaffAlert alert) => alert.link?.path(alert.objectId);

  Future<void> _open(
    BuildContext context,
    StaffAlert alert,
    String? target,
  ) async {
    final alerts = context.read<StaffAlertsBloc>();
    final readBloc = context.read<StaffAlertReadBloc>();
    final l10n = context.l10n;
    if (alert.isUnread) {
      readBloc.add(StaffAlertOpenedEvent(alert.alertId));
      final done = await readBloc.stream.firstWhere(
        (state) => !state.status.isLoading,
      );
      alerts.add(const StaffAlertsRefreshedEvent());
      final failure = done.failure;
      if (failure != null) {
        if (context.mounted) {
          KezinSnackbar.show(
            context,
            message: failure.staffAlertMessage(l10n),
            tone: KezinSnackbarTone.error,
          );
        }
        // Gone meanwhile: the list reloaded; do not open a stale link.
        if (failure.isStaffAlertGone) return;
      }
    }
    if (target != null && context.mounted) context.openAdminPath(target);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<StaffAlertsBloc>();
    final state = context.watch<StaffAlertsBloc>().state;
    final reading = context.watch<StaffAlertReadBloc>().state;
    // The alert being marked read: its button shows the loading state.
    final readingId = reading.status.isLoading ? reading.alertId : null;
    final failure = state.items.isEmpty ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    final offline = failure is NoConnectionFailure;
    // A load over shown rows is a refresh: its progress is the Refresh
    // button's loading state; only an empty table shows its own.
    final loading = state.status.isLoading;
    final refreshing = loading && state.items.isNotEmpty;
    final format = StaffAlertFormatter(l10n);
    return BlocListener<StaffAlertsBloc, StaffAlertsState>(
      listenWhen: (previous, current) =>
          current.status.isSuccess &&
          (previous.status != current.status ||
              previous.unreadCount != current.unreadCount),
      listener: (context, state) => context.read<AdminSectionBadges>().setCount(
        AdminSection.moderation,
        state.unreadCount,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          ModerationSectionHeader(
            screen: ModerationScreen.alerts,
            title: l10n.staffAlertsTitle,
            description: l10n.staffAlertsDescription,
            recordCount: failure == null ? state.totalItems : null,
            actions: [
              KezinButton(
                label: l10n.queueRefresh,
                type: KezinButtonType.text,
                expand: false,
                loading: refreshing,
                onPressed: () => bloc.add(const StaffAlertsRefreshedEvent()),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?notice,
              KezinFilterRow(
                // A toggle hugs its label, so the count is never cut.
                toggles: [
                  KezinFilterField(
                    label: l10n.staffAlertsColumnStatus,
                    child: KezinSegmentedControl(
                      semanticLabel: l10n.staffAlertsColumnStatus,
                      segments: [
                        KezinSegment(label: l10n.staffAlertsFilterAll),
                        KezinSegment(
                          label: l10n.staffAlertsFilterUnread(
                            state.unreadCount,
                          ),
                        ),
                      ],
                      selectedIndex: state.unreadOnly ? 1 : 0,
                      onChanged: (index) => bloc.add(
                        StaffAlertsFilterChangedEvent(unreadOnly: index == 1),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Expanded(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.staffAlertsTableLabel,
              child: KezinTable<StaffAlert>(
                rows: state.items,
                loading: loading && !refreshing,
                empty: KezinTableMessage(
                  title: state.unreadOnly
                      ? l10n.staffAlertsEmptyUnreadTitle
                      : l10n.staffAlertsEmptyTitle,
                  description: l10n.staffAlertsEmptyDescription,
                ),
                error: failure == null
                    ? null
                    : KezinTableMessage(
                        title: offline
                            ? l10n.caseOfflineTitle
                            : l10n.staffAlertsErrorTitle,
                        description: offline
                            ? l10n.caseOfflineDescription
                            : l10n.staffAlertsErrorDescription,
                        actionLabel: l10n.caseRetry,
                        onAction: () =>
                            bloc.add(const StaffAlertsRefreshedEvent()),
                      ),
                onRowTap: (row) => unawaited(_open(context, row, _target(row))),
                columns: [
                  KezinTableColumn<StaffAlert>(
                    label: l10n.staffAlertsColumnType,
                    width: 176,
                    cellBuilder: (context, row) =>
                        KezinTableCell.text(row.type.label(l10n)),
                  ),
                  KezinTableColumn<StaffAlert>(
                    label: l10n.staffAlertsColumnAlert,
                    width: 288,
                    flex: 1,
                    cellBuilder: (context, row) =>
                        KezinTableCell.custom(_AlertText(alert: row)),
                  ),
                  KezinTableColumn<StaffAlert>(
                    label: l10n.staffAlertsColumnReceived,
                    width: 176,
                    cellBuilder: (context, row) =>
                        KezinTableCell.text(format.dateTime(row.createdAt)),
                  ),
                  KezinTableColumn<StaffAlert>(
                    label: l10n.staffAlertsColumnStatus,
                    width: 152,
                    cellBuilder: (context, row) => KezinTableCell.status(
                      KezinStatusLabel(
                        label: row.isUnread
                            ? l10n.staffAlertUnread
                            : l10n.staffAlertRead,
                      ),
                    ),
                  ),
                  KezinTableColumn<StaffAlert>(
                    label: l10n.staffAlertsColumnActions,
                    width: 304,
                    cellBuilder: (context, row) {
                      final target = _target(row);
                      final link = row.link;
                      if (target != null && link != null) {
                        return KezinTableCell.actions([
                          KezinButton(
                            label: link.label(l10n),
                            type: KezinButtonType.outlined,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.staffAlertOpenSemantics(
                              row.title,
                            ),
                            loading: readingId == row.alertId,
                            onPressed: () =>
                                unawaited(_open(context, row, target)),
                          ),
                        ]);
                      }
                      if (!row.isUnread) return const KezinTableCell.text('');
                      return KezinTableCell.actions([
                        KezinButton(
                          label: l10n.staffAlertMarkRead,
                          type: KezinButtonType.text,
                          size: KezinButtonSize.small,
                          expand: false,
                          semanticLabel: l10n.staffAlertMarkReadSemantics(
                            row.title,
                          ),
                          loading: readingId == row.alertId,
                          onPressed: () => unawaited(_open(context, row, null)),
                        ),
                      ]);
                    },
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
                        rangeLabel: l10n.caseGroupPagination(
                          state.page,
                          state.totalPages,
                        ),
                        onChanged: (index) =>
                            bloc.add(StaffAlertsPageChangedEvent(index + 1)),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What happened, over what to do about it. An unread alert is bold; the
/// status column says it in words.
class _AlertText extends StatelessWidget {
  const _AlertText({required this.alert});

  final StaffAlert alert;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing2,
      children: [
        Text(
          alert.title,
          style:
              (alert.isUnread
                      ? context.kezinTextEmphasized.bodyMedium
                      : text.bodyMedium)
                  ?.copyWith(color: scheme.onSurface),
        ),
        Text(
          alert.body,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
