import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_assignee_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/queue_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The filter panel of the queue (BRQ-13 S1 step 2): a
/// `KezinDesktopFilterPanel` with the queue's filter groups. Choices are
/// kept as a draft and reach the queue only on Apply. Opening the panel
/// moves keyboard focus to its first control.
class QueueFilterPanel extends StatefulWidget {
  const QueueFilterPanel({
    required this.filter,
    required this.onApply,
    required this.onClose,
    super.key,
  });

  /// The filters now applied.
  final QueueFilter filter;
  final ValueChanged<QueueFilter> onApply;
  final VoidCallback onClose;

  @override
  State<QueueFilterPanel> createState() => _QueueFilterPanelState();
}

class _QueueFilterPanelState extends State<QueueFilterPanel> {
  static const _all = 'all';

  late QueueFilter _draft = widget.filter;

  /// Holds the panel's controls; on open, focus moves to the first one. Not
  /// a scope: the route of the panel keeps the focus in it.
  final _panel = FocusNode(
    debugLabel: 'Queue filter panel',
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final first = _panel.traversalDescendants.firstOrNull;
      first?.requestFocus();
    });
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = KezinFilterOption(id: _all, label: l10n.queueFilterAll);
    return Focus(
      focusNode: _panel,
      canRequestFocus: false,
      child: KezinDesktopFilterPanel(
        title: l10n.queueFilters,
        subtitle: l10n.queueFiltersSubtitle,
        resetLabel: l10n.queueFiltersReset,
        onReset: _draft.isActive
            ? () => setState(() => _draft = QueueFilter.none)
            : null,
        applyLabel: l10n.queueFiltersApply,
        onApply: () => widget.onApply(_draft),
        onClose: widget.onClose,
        content: KezinQueueFilterContent(
          groups: [
            KezinQueueFilterGroup(
              title: l10n.queueFilterItemKind,
              options: [
                all,
                for (final kind in QueueItemKind.values)
                  KezinFilterOption(id: kind.name, label: kind.label(l10n)),
              ],
              selectedId: _draft.itemKind?.name ?? _all,
              onSelected: (id) => _change(
                itemKind: QueueItemKind.values.asNameMap()[id],
                clearItemKind: id == _all,
              ),
            ),
            KezinQueueFilterGroup(
              title: l10n.queueFilterCaseKind,
              options: [
                all,
                for (final kind in ReportCaseKind.values)
                  KezinFilterOption(id: kind.name, label: kind.label(l10n)),
              ],
              selectedId: _draft.caseKind?.name ?? _all,
              onSelected: (id) => _change(
                caseKind: ReportCaseKind.values.asNameMap()[id],
                clearCaseKind: id == _all,
              ),
            ),
            KezinQueueFilterGroup(
              title: l10n.queueFilterSeverity,
              options: [
                all,
                for (final severity in ReportSeverity.values)
                  KezinFilterOption(
                    id: severity.name,
                    label: severity.name.toUpperCase(),
                    semanticLabel: severity.spoken(l10n),
                  ),
              ],
              selectedId: _draft.severity?.name ?? _all,
              onSelected: (id) => _change(
                severity: ReportSeverity.values.asNameMap()[id],
                clearSeverity: id == _all,
              ),
            ),
            KezinQueueFilterGroup(
              title: l10n.queueFilterStatus,
              options: [
                all,
                // The queue lists open cases only; an answered or closed
                // one is found by its number.
                for (final status in const [
                  ReportCaseStatus.received,
                  ReportCaseStatus.triaged,
                  ReportCaseStatus.decided,
                ])
                  KezinFilterOption(id: status.name, label: status.label(l10n)),
              ],
              selectedId: _draft.status?.name ?? _all,
              onSelected: (id) => _change(
                status: ReportCaseStatus.values.asNameMap()[id],
                clearStatus: id == _all,
              ),
            ),
            KezinQueueFilterGroup(
              title: l10n.queueFilterAssignee,
              options: [
                KezinFilterOption(
                  id: QueueAssigneeFilter.anyone.name,
                  label: l10n.queueFilterAssigneeAnyone,
                ),
                KezinFilterOption(
                  id: QueueAssigneeFilter.me.name,
                  label: l10n.queueFilterAssigneeMe,
                ),
                KezinFilterOption(
                  id: QueueAssigneeFilter.unassigned.name,
                  label: l10n.queueFilterAssigneeUnassigned,
                ),
              ],
              selectedId: _draft.assignee.name,
              onSelected: (id) => _change(
                assignee:
                    QueueAssigneeFilter.values.asNameMap()[id] ??
                    QueueAssigneeFilter.anyone,
              ),
            ),
          ],
          overdueOnlyLabel: l10n.queueFilterOverdueOnly,
          overdueOnly: _draft.overdueOnly,
          onOverdueOnlyChanged: (value) => _change(overdueOnly: value),
        ),
      ),
    );
  }

  void _change({
    QueueItemKind? itemKind,
    bool clearItemKind = false,
    ReportCaseKind? caseKind,
    bool clearCaseKind = false,
    ReportSeverity? severity,
    bool clearSeverity = false,
    ReportCaseStatus? status,
    bool clearStatus = false,
    QueueAssigneeFilter? assignee,
    bool? overdueOnly,
  }) => setState(
    () => _draft = QueueFilter(
      itemKind: clearItemKind ? null : itemKind ?? _draft.itemKind,
      caseKind: clearCaseKind ? null : caseKind ?? _draft.caseKind,
      severity: clearSeverity ? null : severity ?? _draft.severity,
      status: clearStatus ? null : status ?? _draft.status,
      assignee: assignee ?? _draft.assignee,
      overdueOnly: overdueOnly ?? _draft.overdueOnly,
    ),
  );
}
