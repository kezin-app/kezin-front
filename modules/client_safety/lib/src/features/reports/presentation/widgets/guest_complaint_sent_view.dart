import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_receipt.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// The acknowledgment of a guest complaint: the case number and the
/// deadline; the reasoned reply comes by e-mail (BRQ-11 R2, AC3).
class GuestComplaintSentView extends StatelessWidget {
  const GuestComplaintSentView({
    required this.receipt,
    required this.email,
    required this.onDone,
    super.key,
  });

  final GuestComplaintReceipt receipt;
  final String email;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMMd(locale).format(receipt.dueAt.toLocal());
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        KezinReportSent(
          title: l10n.guestComplaintSentTitle,
          body: l10n.guestComplaintSentBody(email),
          details: l10n.reportSentDetails(receipt.caseNumber, date),
          doneLabel: l10n.reportSentDone,
          onDone: onDone,
        ),
      ],
    );
  }
}
