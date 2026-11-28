import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/common/presentation/extensions/admin_auth_context_x.dart';
import 'package:material_ui/material_ui.dart';

extension StaffSessionEndReasonTextX on StaffSessionEndReason {
  String message(BuildContext context) => switch (this) {
    StaffSessionEndReason.idle => context.l10n.authSessionEndedIdle,
    StaffSessionEndReason.revoked => context.l10n.authSessionEndedRevoked,
  };
}
