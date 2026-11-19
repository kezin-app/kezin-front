import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/domain/entities/users_query.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UsersActiveFiltersBar extends StatelessWidget {
  const UsersActiveFiltersBar({
    required this.query,
    required this.onStatusCleared,
    required this.onRoleCleared,
    required this.onIsVerifiedCleared,
    required this.onIsProfileCompletedCleared,
    required this.onCreatedAtRangeCleared,
    super.key,
  });

  final UsersQuery query;
  final VoidCallback onStatusCleared;
  final VoidCallback onRoleCleared;
  final VoidCallback onIsVerifiedCleared;
  final VoidCallback onIsProfileCompletedCleared;
  final VoidCallback onCreatedAtRangeCleared;

  @override
  Widget build(BuildContext context) {
    if (!query.hasFilters) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Wrap(
      spacing: DesignSpacingTokens.xs,
      runSpacing: DesignSpacingTokens.xs,
      children: [
        if (query.status case final UserStatus status)
          KezinInputChip(
            label: l10n.usersActiveFilter(
              l10n.usersStatusFilterLabel,
              status.localizedName(l10n),
            ),
            onRemoved: onStatusCleared,
          ),
        if (query.role case final UserRole role)
          KezinInputChip(
            label: l10n.usersActiveFilter(
              l10n.usersRoleFilterLabel,
              role.localizedName(l10n),
            ),
            onRemoved: onRoleCleared,
          ),
        if (query.isVerified case final bool isVerified)
          KezinInputChip(
            label: l10n.usersActiveFilter(
              l10n.usersVerifiedFilterLabel,
              isVerified ? l10n.usersYes : l10n.usersNo,
            ),
            onRemoved: onIsVerifiedCleared,
          ),
        if (query.isProfileCompleted case final bool isProfileCompleted)
          KezinInputChip(
            label: l10n.usersActiveFilter(
              l10n.usersProfileCompletedFilterLabel,
              isProfileCompleted ? l10n.usersYes : l10n.usersNo,
            ),
            onRemoved: onIsProfileCompletedCleared,
          ),
        if (query.createdAtFrom != null || query.createdAtTo != null)
          KezinInputChip(
            label: l10n.usersActiveFilter(
              l10n.usersColumnCreatedAt,
              _dateRangeLabel(context, query),
            ),
            onRemoved: onCreatedAtRangeCleared,
          ),
      ],
    );
  }

  String _dateRangeLabel(BuildContext context, UsersQuery query) {
    final format = DateFormat.yMd(Localizations.localeOf(context).toString());
    final createdAtFrom = query.createdAtFrom;
    final createdAtTo = query.createdAtTo;
    final start = createdAtFrom == null
        ? ''
        : format.format(createdAtFrom.toLocal());
    final end = createdAtTo == null ? '' : format.format(createdAtTo.toLocal());
    return '$start - $end';
  }
}
