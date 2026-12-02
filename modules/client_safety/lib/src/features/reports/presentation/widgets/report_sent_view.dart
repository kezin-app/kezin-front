import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// The acknowledgment of a report: the case number and the reply deadline
/// (BRQ-11 S1 step 3, R2, AC1). A report that was already filed shows the
/// existing case number (A3, AC4).
class ReportSentView extends StatelessWidget {
  const ReportSentView({
    required this.receipt,
    required this.onDone,
    this.blocked = false,
    super.key,
  });

  final ReportReceipt receipt;
  final VoidCallback onDone;

  /// The author was blocked as well ("Also block this user").
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMMd(locale).format(receipt.dueAt.toLocal());
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        KezinReportSent(
          title: receipt.isExisting
              ? l10n.reportSentExistingTitle
              : l10n.reportSentTitle,
          body: receipt.isExisting
              ? l10n.reportSentExistingBody
              : blocked
              ? '${l10n.reportSentBody} ${l10n.reportSentBlocked}'
              : l10n.reportSentBody,
          details: l10n.reportSentDetails(receipt.caseNumber, date),
          doneLabel: l10n.reportSentDone,
          onDone: onDone,
        ),
      ],
    );
  }
}
