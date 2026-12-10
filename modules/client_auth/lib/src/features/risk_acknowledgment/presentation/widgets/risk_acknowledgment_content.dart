import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/widgets/legal_document_link.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The text, the document links, the required checkbox and the two actions
/// of the risk acknowledgment (BRQ-01 S6.1, S6.2, R14, A21). The checkbox is
/// never pre-ticked; Continue stays disabled until it is ticked, and shows
/// its loading state while the acceptance is stored.
class RiskAcknowledgmentContent extends StatelessWidget {
  const RiskAcknowledgmentContent({
    required this.kind,
    required this.documents,
    required this.checked,
    required this.submitting,
    required this.onCheckChanged,
    required this.onContinue,
    required this.onDecline,
    super.key,
  });

  final AcknowledgmentKind kind;
  final List<AcknowledgmentDocument> documents;
  final bool checked;
  final bool submitting;
  final ValueChanged<bool> onCheckChanged;
  final VoidCallback onContinue;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final organizer = kind == AcknowledgmentKind.organizer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KezinSpacing.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.riskAckHeadline,
                    style: text.headlineSmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  organizer ? l10n.riskAckOrganizerBody : l10n.riskAckBody,
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KezinSpacing.spacing8,
                  children: [
                    LegalDocumentLink(
                      label: l10n.registrationTermsLink,
                      title: l10n.registrationTermsLink,
                      summary: l10n.registrationTermsSummary,
                      documentType: 'terms_of_service',
                    ),
                    LegalDocumentLink(
                      label: l10n.riskAckCommunityRulesLink,
                      title: l10n.riskAckCommunityRulesLink,
                      summary: l10n.riskAckCommunityRulesSummary,
                      documentType: 'community_rules',
                    ),
                    if (organizer)
                      LegalDocumentLink(
                        label: l10n.riskAckOrganizerTermsLink,
                        title: l10n.riskAckOrganizerTermsLink,
                        summary: l10n.riskAckOrganizerTermsSummary,
                        documentType: 'organizer_terms',
                      ),
                  ],
                ),
                KezinCheckbox(
                  selection: checked
                      ? KezinCheckboxSelection.checked
                      : KezinCheckboxSelection.unchecked,
                  label: l10n.riskAckCheckboxLabel,
                  description: l10n.riskAckCheckboxDescription,
                  availability: submitting
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                  onChanged: onCheckChanged,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing8,
            children: [
              KezinButton(
                label: l10n.riskAckContinue,
                loading: submitting,
                onPressed: checked ? onContinue : null,
              ),
              KezinButton(
                label: l10n.riskAckDecline,
                type: KezinButtonType.text,
                onPressed: submitting ? null : onDecline,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
