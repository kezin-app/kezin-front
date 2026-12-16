import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/features/scanner/presentation/extensions/attendance_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The answer of a scan: the outcome ([outcome], BRQ-06 S1 step 3, A3, A5) or
/// the refusal ([failure], A1, A2, A6) with the way to scan again.
class ScannerResult extends StatelessWidget {
  const ScannerResult({
    required this.onDone,
    required this.onScanAgain,
    this.outcome,
    this.failure,
    super.key,
  });

  final ScanOutcome? outcome;
  final Failure? failure;
  final VoidCallback onDone;
  final VoidCallback onScanAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure is AttendanceFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: failure.scanTitle(context),
        description: failure.scanDescription(context),
        primaryActionLabel: l10n.scannerScanAgain,
        onPrimaryAction: onScanAgain,
        secondaryActionLabel: l10n.scannerBack,
        onSecondaryAction: onDone,
      );
    }
    if (failure != null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.error,
        illustration: StatusIllustration.error,
        title: l10n.scannerErrorTitle,
        description: failure.messageTextOrDefault(context),
        primaryActionLabel: l10n.scannerScanAgain,
        onPrimaryAction: onScanAgain,
        secondaryActionLabel: l10n.scannerBack,
        onSecondaryAction: onDone,
      );
    }
    final (status, title, description) = switch (outcome) {
      ScanOutcome.alreadyRecorded => (
        KezinAnswerPageStatus.success,
        l10n.scannerAlreadyTitle,
        l10n.scannerAlreadyDescription,
      ),
      ScanOutcome.queued => (
        KezinAnswerPageStatus.offline,
        l10n.scannerQueuedTitle,
        l10n.scannerQueuedDescription,
      ),
      ScanOutcome.joinedAndCheckedIn => (
        KezinAnswerPageStatus.success,
        l10n.scannerJoinedTitle,
        l10n.scannerJoinedDescription,
      ),
      _ => (
        KezinAnswerPageStatus.success,
        l10n.scannerDoneTitle,
        l10n.scannerDoneDescription,
      ),
    };
    return KezinAnswerPage(
      status: status,
      illustration: status == KezinAnswerPageStatus.offline
          ? StatusIllustration.offline
          : StatusIllustration.success,
      title: title,
      description: description,
      primaryActionLabel: l10n.scannerDone,
      onPrimaryAction: onDone,
    );
  }
}
