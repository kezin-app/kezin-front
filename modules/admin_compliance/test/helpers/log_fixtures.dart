import 'package:admin_compliance/src/common/domain/entities/log_actor.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class MockSession extends Mock implements AdminStaffSessionContract {}

final fixtureNow = DateTime.utc(2026, 12, 1, 10);

AdminCurrentStaff staffOf(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-${role.name}',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

const staffActor = LogActor(
  kind: LogActorKind.staff,
  userId: 'a0000000-0000-4000-8000-000000000001',
  displayName: 'Aigerim Admin',
  role: AdminStaffRole.admin,
);

const emergencyActor = LogActor(
  kind: LogActorKind.staff,
  userId: 'a0000000-0000-4000-8000-000000000003',
  displayName: 'Emergency admin',
  role: AdminStaffRole.admin,
  isEmergency: true,
);

ActionLogEntry actionEntry({
  String id = 'entry-1',
  LogActor actor = staffActor,
  String action = 'reports.moderation_action.applied',
  Duration age = const Duration(hours: 1),
}) => ActionLogEntry(
  entryId: id,
  occurredAt: fixtureNow.subtract(age),
  actor: actor,
  action: action,
  module: 'reports',
  objectType: 'report_case',
  objectId: 'c0000000-0000-4000-8000-000000000412',
  caseId: 'c0000000-0000-4000-8000-000000000412',
  ruleCode: 'R3',
  reason: 'Repeated spam',
  details: const {'sequence': 1},
  requestId: 'req-1',
  entryHash: 'abcdef0123456789',
);

LogPage<T> pageOf<T>(List<T> items, {int page = 1, int totalPages = 1}) =>
    LogPage(
      items: items,
      page: page,
      totalPages: totalPages,
      totalItems: items.length,
    );

AccessLogEntry accessEntry({
  String id = 'access-1',
  AccessKind kind = AccessKind.profileView,
  LogActor actor = staffActor,
  String? reason = 'Handling a data-subject request',
}) => AccessLogEntry(
  entryId: id,
  occurredAt: fixtureNow.subtract(const Duration(hours: 2)),
  actor: actor,
  kind: kind,
  objectType: 'user',
  objectId: 'b0000000-0000-4000-8000-000000000001',
  reason: reason,
  purgeAfter: '2027-11-30',
);
