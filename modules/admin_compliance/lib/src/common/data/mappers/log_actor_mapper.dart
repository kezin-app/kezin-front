import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/common/domain/entities/log_actor.dart';
import 'package:shared/admin_navigation.dart';

extension LogActorMapper on api.AdminAuditActor {
  LogActor toEntity() => LogActor(
    kind: actorKind == api.AdminAuditActorActorKind.system
        ? LogActorKind.system
        : LogActorKind.staff,
    userId: userId,
    displayName: displayName,
    role: switch (role) {
      api.StaffRole.superAdmin => AdminStaffRole.superAdmin,
      api.StaffRole.admin => AdminStaffRole.admin,
      api.StaffRole.moderator => AdminStaffRole.moderator,
      api.StaffRole.support => AdminStaffRole.support,
      null => null,
    },
    isEmergency: isEmergency,
  );
}
