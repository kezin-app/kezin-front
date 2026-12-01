import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/presentation/extensions/user_search_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The status of an account as a `KezinStatusLabel`: the tone and icon come
/// from [AdminUserStatusLabelX.tone] (UX-DR12).
class UserStatusChip extends StatelessWidget {
  const UserStatusChip({required this.status, super.key});

  final AdminUserStatus status;

  @override
  Widget build(BuildContext context) => KezinStatusLabel(
    label: status.label(context.l10n),
    tone: status.tone,
    icon: status.icon,
  );
}
