import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/extensions/staff_account_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// The select of the new role in the role-change dialog; the choice lives in
/// [role] so the dialog's request reads it.
class StaffRolePicker extends StatelessWidget {
  const StaffRolePicker({required this.role, super.key});

  final ValueNotifier<AdminStaffRole> role;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<AdminStaffRole>(
      valueListenable: role,
      builder: (context, value, _) => KezinSelectField<AdminStaffRole>(
        label: l10n.staffNewRoleLabel,
        options: [
          for (final option in AdminStaffRole.values)
            KezinSelectOption(value: option, label: option.label(l10n)),
        ],
        value: value,
        required: true,
        onChanged: (next) {
          if (next != null) role.value = next;
        },
      ),
    );
  }
}
