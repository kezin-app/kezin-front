import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// A scan of a user who is not a participant yet, before the start of an
/// Open event with free seats (BRQ-06 A2, AC12; BRQ-05 A13): one action
/// joins and marks attendance together.
class ScannerJoinOffer extends StatelessWidget {
  const ScannerJoinOffer({
    required this.onJoin,
    required this.onCancel,
    this.joining = false,
    super.key,
  });

  final VoidCallback onJoin;
  final VoidCallback onCancel;

  /// The join is sent: the action shows its loading state and the offer
  /// stays on the screen; Cancel does nothing until the answer.
  final bool joining;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAnswerPage(
      status: KezinAnswerPageStatus.empty,
      illustration: StatusIllustration.empty,
      title: l10n.scannerJoinOfferTitle,
      description: l10n.scannerJoinOfferDescription,
      primaryActionLabel: l10n.scannerJoinAndCheckIn,
      onPrimaryAction: onJoin,
      primaryActionLoading: joining,
      secondaryActionLabel: l10n.scannerCancel,
      onSecondaryAction: joining ? () {} : onCancel,
    );
  }
}
