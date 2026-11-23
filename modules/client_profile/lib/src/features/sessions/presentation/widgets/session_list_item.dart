import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

/// One session in the sessions `KezinListGroup`: a static row with the
/// device and the last activity; swiping reveals the revoke action.
class SessionListItem extends StatelessWidget implements KezinGroupedRow {
  const SessionListItem({
    required this.title,
    required this.subtitle,
    super.key,
    this.onRevoke,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onRevoke;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          CustomSlidableAction(
            onPressed: onRevoke == null ? null : (_) => onRevoke?.call(),
            backgroundColor: context.kezinColors.error,
            foregroundColor: context.kezinColors.onError,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KezinIcon(KezinIcons.close, color: context.kezinColors.onError),
                const SizedBox(height: KezinSpacing.spacing4),
                Text(
                  context.l10n.revokeSession,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      child: KezinSettingsRow(
        title: title,
        description: subtitle,
        accessory: KezinSettingsAccessory.none,
      ),
    );
  }
}
