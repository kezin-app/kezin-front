import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The consents C1, C2 and C5 with the time they were recorded and the
/// version of each document (BRQ-13 S3 step 2). The screen shows the
/// section only for the views that carry consents (R7, AC8).
class UserProfileConsentsSection extends StatelessWidget {
  const UserProfileConsentsSection({required this.consents, super.key});

  final List<UserConsent> consents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AdminUsersFormatter(l10n);
    return KezinCaseSection(
      title: l10n.profileSectionConsents,
      child: KezinCaseFacts(
        facts: [
          for (final consent in consents)
            KezinCaseFact(
              label: consent.type.label(l10n),
              value: l10n.profileConsentLine(
                consent.granted
                    ? l10n.profileConsentGiven
                    : l10n.profileConsentWithdrawn,
                format.dateTime(consent.recordedAt),
                consent.documents.map((d) => d.version).join(', '),
              ),
            ),
        ],
        minColumnWidth: 320,
      ),
    );
  }
}
