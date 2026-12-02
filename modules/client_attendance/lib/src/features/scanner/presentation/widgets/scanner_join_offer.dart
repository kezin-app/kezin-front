import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// A scan of a user who is not a participant yet, before the start of an
/// Open event with free seats (BRQ-06 A2, AC12; BRQ-05 A13): one action
/// joins and marks attendance together.
class ScannerJoinOffer extends StatelessWidget {
  const ScannerJoinOffer({
    required this.onJoin,
    required this.onCancel,
    super.key,
  });

  final VoidCallback onJoin;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAnswerPage(
      status: KezinAnswerPageStatus.empty,
      title: l10n.scannerJoinOfferTitle,
      description: l10n.scannerJoinOfferDescription,
      primaryActionLabel: l10n.scannerJoinAndCheckIn,
      onPrimaryAction: onJoin,
      secondaryActionLabel: l10n.scannerCancel,
      onSecondaryAction: onCancel,
    );
  }
}
