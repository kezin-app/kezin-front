import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The counter and the rows of «Кто был» (BRQ-06 S2 step 1, R11, AC14): the
/// Organizer first, ticked and locked; each other row has its own checkbox.
/// The counter follows the ticks while the screen is editable
/// («Отмечено N из M», the Organizer included) and shows «Пришли N из M»
/// once the changes are closed; never a percent (R8).
class CheckOffContent extends StatelessWidget {
  const CheckOffContent({
    required this.view,
    required this.ticked,
    required this.onToggle,
    super.key,
  });

  final RosterView view;
  final Set<String> ticked;

  /// A row was tapped: the row and whether it should now be ticked.
  final void Function(RosterItem item, {required bool ticked}) onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = view.summary;
    final readOnly = view.isReadOnly;
    final total = view.items.length > summary.totalCount
        ? view.items.length
        : summary.totalCount;
    final title = switch ((readOnly, summary.recordingStatus)) {
      (true, RecordingStatus.notRecorded) => l10n.checkOffNotRecorded,
      (true, _) => l10n.checkOffCame(summary.markedCount, summary.totalCount),
      _ => l10n.checkOffMarked(ticked.length, total),
    };
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        KezinAttendanceSummary(
          title: title,
          hint: readOnly ? l10n.checkOffReadOnlyHint : null,
        ),
        const SizedBox(height: KezinSpacing.spacing8),
        for (final item in view.items)
          KezinParticipantRow(
            key: ValueKey(item.userId),
            role: KezinParticipantRole.attendance,
            name: item.displayName,
            caption: item.isOrganizer ? l10n.checkOffOrganizer : null,
            avatar: resolveMediaImage(
              item.avatarUrl,
              baseUrl: Env.api.url,
              version: item.avatarUrl,
              maxWidth: mediaDecodeSize(
                context,
                KezinAvatarSize.medium.dimension,
              ),
            ),
            attended: ticked.contains(item.userId),
            attendanceLocked: item.locked,
            onAttendedChanged: item.editable && !item.locked && !readOnly
                ? (value) => onToggle(item, ticked: value)
                : null,
          ),
      ],
    );
  }
}
