import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The step before a profile is read when it is not opened from a case:
/// staff choose why they open it, and only then is the profile requested
/// with that `access_reason` (BRQ-13 R7). "Open profile" stays off until a
/// reason is chosen.
class UserAccessReasonStep extends StatefulWidget {
  const UserAccessReasonStep({
    required this.onChosen,
    required this.onBack,
    super.key,
  });

  final ValueChanged<UserAccessReason> onChosen;

  /// Leaves the step without opening the profile.
  final VoidCallback onBack;

  @override
  State<UserAccessReasonStep> createState() => _UserAccessReasonStepState();
}

class _UserAccessReasonStepState extends State<UserAccessReasonStep> {
  UserAccessReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = _reason;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.profileReasonTitle,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing24,
          children: [
            KezinAdminPageHeader(
              title: l10n.profileReasonTitle,
              description: l10n.profileReasonDescription,
              onBack: widget.onBack,
            ),
            Wrap(
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                for (final reason in UserAccessReason.values)
                  KezinChoiceChip(
                    label: reason.label(l10n),
                    selected: reason == _reason,
                    onSelected: () => setState(() => _reason = reason),
                  ),
              ],
            ),
            KezinButton(
              label: l10n.profileReasonOpen,
              expand: false,
              onPressed: reason == null ? null : () => widget.onChosen(reason),
            ),
          ],
        ),
      ),
    );
  }
}
