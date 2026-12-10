import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// How people join (BRQ-04 S1): two radios, "Open" and "By approval", each
/// with a line saying what it means.
class EventEditorJoinPolicy extends StatelessWidget {
  const EventEditorJoinPolicy({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final DraftJoinPolicy value;
  final ValueChanged<DraftJoinPolicy> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing8,
      children: [
        Text(
          l10n.eventEditorJoinPolicyLabel,
          style: context.kezinText.labelLarge,
        ),
        KezinRadioGroup<DraftJoinPolicy>(
          groupValue: value,
          onChanged: onChanged,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KezinRadio<DraftJoinPolicy>(
                value: DraftJoinPolicy.open,
                label: l10n.eventEditorJoinOpen,
                description: l10n.eventEditorJoinOpenDescription,
              ),
              KezinRadio<DraftJoinPolicy>(
                value: DraftJoinPolicy.approval,
                label: l10n.eventEditorJoinApproval,
                description: l10n.eventEditorJoinApprovalDescription,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
