import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The assignment controls of an opened case (BRQ-13 4.7 case.assignee):
/// assign to me, to another staff member, or unassign. Support gets none
/// (read-only, BRQ-13 4.2), so the whole bar is left out for it. One request
/// runs at a time; the buttons wait while it does and the one that started
/// it shows the loading state.
class CaseAssignmentBar extends StatefulWidget {
  const CaseAssignmentBar({required this.opened, super.key});

  final OpenedCase opened;

  @override
  State<CaseAssignmentBar> createState() => _CaseAssignmentBarState();
}

class _CaseAssignmentBarState extends State<CaseAssignmentBar> {
  static const _meKey = 'me';
  static const _nobodyKey = 'nobody';

  /// The button that sent the request in flight.
  String? _requested;

  @override
  Widget build(BuildContext context) {
    final opened = widget.opened;
    if (!opened.canAssign) return const SizedBox.shrink();
    final l10n = context.l10n;
    final detail = opened.detail;
    final busy = context.select<CaseAssignmentBloc, bool>(
      (bloc) => bloc.state.status.isLoading,
    );
    final bloc = context.read<CaseAssignmentBloc>();
    final closed = detail.status == ReportCaseStatus.closed;
    void assign(CaseAssignee assignee, String key) {
      setState(() => _requested = key);
      bloc.add(
        CaseAssignmentRequestedEvent(caseId: detail.caseId, assignee: assignee),
      );
    }

    bool loading(String key) => busy && _requested == key;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.caseFactAssignee,
      child: Wrap(
        spacing: KezinSpacing.spacing8,
        runSpacing: KezinSpacing.spacing8,
        children: [
          KezinButton(
            label: l10n.caseAssignToMe,
            type: KezinButtonType.outlined,
            size: KezinButtonSize.small,
            expand: false,
            loading: loading(_meKey),
            onPressed: busy || closed
                ? null
                : () => assign(const CaseAssigneeMe(), _meKey),
          ),
          for (final staff in opened.assignableStaff)
            KezinButton(
              label: l10n.caseAssignTo(staff.displayName),
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              loading: loading(staff.userId),
              onPressed: busy || closed
                  ? null
                  : () => assign(CaseAssigneeStaff(staff.userId), staff.userId),
            ),
          if (detail.assignee != null)
            KezinButton(
              label: l10n.caseUnassign,
              type: KezinButtonType.text,
              size: KezinButtonSize.small,
              expand: false,
              loading: loading(_nobodyKey),
              onPressed: busy || closed
                  ? null
                  : () => assign(const CaseAssigneeNobody(), _nobodyKey),
            ),
        ],
      ),
    );
  }
}
