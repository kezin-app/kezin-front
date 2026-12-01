import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';

extension AccountStatusMapper on AccountStatus {
  AdminUserStatus toEntity() => switch (this) {
    AccountStatus.active => AdminUserStatus.active,
    AccountStatus.suspended => AdminUserStatus.suspended,
    AccountStatus.banned => AdminUserStatus.banned,
    AccountStatus.deletionRequested => AdminUserStatus.deletionRequested,
    AccountStatus.deleted => AdminUserStatus.deleted,
  };
}

extension AdminUserStatusApiMapper on AdminUserStatus {
  AccountStatus toApi() => switch (this) {
    AdminUserStatus.active => AccountStatus.active,
    AdminUserStatus.suspended => AccountStatus.suspended,
    AdminUserStatus.banned => AccountStatus.banned,
    AdminUserStatus.deletionRequested => AccountStatus.deletionRequested,
    AdminUserStatus.deleted => AccountStatus.deleted,
  };
}
