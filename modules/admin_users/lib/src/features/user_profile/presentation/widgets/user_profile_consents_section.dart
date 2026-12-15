import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The consents C1, C2 and C5, each on its own: given or not given, the time
/// of its latest record and the version of every document under the name of
/// the document (BRQ-13 S3 step 2). The screen shows the section only for the
/// views that carry consents (R7, AC8).
class UserProfileConsentsSection extends StatelessWidget {
  const UserProfileConsentsSection({required this.states, super.key});

  final List<UserConsentState> states;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AdminUsersFormatter(l10n);
    return KezinCaseSection(
      title: l10n.profileSectionConsents,
      child: KezinCaseFacts(
        facts: [
          for (final state in states)
            KezinCaseFact(
              label: state.type.label(l10n),
              value: [
                if (state.recordedAt case final recordedAt?)
                  l10n.profileConsentLine(
                    state.label(l10n),
                    format.dateTime(recordedAt),
                  )
                else
                  state.label(l10n),
                for (final document in state.documents)
                  l10n.profileConsentDocument(
                    document.name(l10n),
                    document.version,
                  ),
              ].join('\n'),
            ),
        ],
        minColumnWidth: 320,
      ),
    );
  }
}
