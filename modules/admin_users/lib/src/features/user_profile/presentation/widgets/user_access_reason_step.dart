import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The step before a profile is read when it is not opened from a case:
/// staff choose why they open it, and only then is the profile requested
/// with that `access_reason` (BRQ-13 R7). "Open profile" stays off until a
/// reason is chosen.
class UserAccessReasonStep extends StatefulWidget {
  const UserAccessReasonStep({required this.onChosen, super.key});

  final ValueChanged<UserAccessReason> onChosen;

  @override
  State<UserAccessReasonStep> createState() => _UserAccessReasonStepState();
}

class _UserAccessReasonStepState extends State<UserAccessReasonStep> {
  UserAccessReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = _reason;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing24),
          child: Semantics(
            container: true,
            label: l10n.profileReasonTitle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                Text(
                  l10n.profileReasonTitle,
                  style: context.kezinTextEmphasized.headlineSmall,
                ),
                Text(
                  l10n.profileReasonDescription,
                  style: context.kezinText.bodyMedium?.copyWith(
                    color: context.kezinColors.onSurfaceVariant,
                  ),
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
                  onPressed: reason == null
                      ? null
                      : () => widget.onChosen(reason),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
