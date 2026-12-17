import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/admin_auth.dart';
import 'package:shared/admin_navigation.dart';

const admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@example.test',
  displayName: 'Admin',
  role: AdminStaffRole.admin,
  isEmergency: false,
);

api.AuthStaffSessionResponse sessionResponse({
  String accessToken = 'access-1',
  api.StaffRole role = api.StaffRole.admin,
  bool isEmergency = false,
}) => api.AuthStaffSessionResponse(
  accessToken: accessToken,
  tokenType: api.AuthStaffSessionResponseTokenType.bearer,
  accessExpiresAt: DateTime.utc(2026, 11, 27, 10, 5),
  idleExpiresAt: DateTime.utc(2026, 11, 27, 10, 30),
  staff: api.AuthStaffIdentity(
    userId: 'staff-admin',
    email: 'admin@example.test',
    displayName: 'Admin',
    role: role,
    isEmergency: isEmergency,
  ),
);

const moderator = StaffMember(
  userId: 'staff-moderator',
  email: 'moderator@example.test',
  displayName: 'Moderator',
  role: AdminStaffRole.moderator,
  isEmergency: false,
);

api.AuthStaffMeResponse meResponse() => api.AuthStaffMeResponse(
  staff: sessionResponse().staff,
  idleExpiresAt: DateTime.utc(2026, 11, 27, 10, 30),
);
