import 'package:admin_api/admin_api.dart';

/// The seed of the fake log servers: a few staff members (one of them the
/// emergency admin account), the system, and entries spread over the last
/// days. Deterministic for a given `now`.
abstract final class FakeLogSeed {
  static const adminId = 'a0000000-0000-4000-8000-000000000001';
  static const moderatorId = 'a0000000-0000-4000-8000-000000000002';
  static const emergencyId = 'a0000000-0000-4000-8000-000000000003';
  static const caseId = 'c0000000-0000-4000-8000-000000000412';

  static const _admin = AdminAuditActor(
    actorKind: AdminAuditActorActorKind.staff,
    userId: adminId,
    displayName: 'Aigerim Admin',
    role: StaffRole.admin,
    isEmergency: false,
  );
  static const _moderator = AdminAuditActor(
    actorKind: AdminAuditActorActorKind.staff,
    userId: moderatorId,
    displayName: 'Marat Moderator',
    role: StaffRole.moderator,
    isEmergency: false,
  );
  static const _emergency = AdminAuditActor(
    actorKind: AdminAuditActorActorKind.staff,
    userId: emergencyId,
    displayName: 'Emergency admin',
    role: StaffRole.admin,
    isEmergency: true,
  );
  static const _system = AdminAuditActor(
    actorKind: AdminAuditActorActorKind.system,
    userId: null,
    displayName: null,
    role: null,
    isEmergency: false,
  );

  static String _uuid(String prefix, int n) =>
      '$prefix-0000-4000-8000-${n.toRadixString(16).padLeft(12, '0')}';

  static String _hash(int n) {
    final unit = n.toRadixString(16).padLeft(8, '0');
    return List.filled(8, unit).join();
  }

  /// 60 action entries, newest first by index; every sixth is the emergency
  /// admin account's, every tenth the system's.
  static List<AdminAuditActionEntry> actionEntries(DateTime now) {
    const templates = [
      (
        'reports.moderation_action.applied',
        'reports',
        'report_case',
        true,
        'Repeated spam after a warning',
      ),
      (
        'reports.case.replied',
        'reports',
        'report_case',
        true,
        'Reply to the reporter',
      ),
      (
        'users.account.suspended',
        'users',
        'user',
        false,
        'Suspension after a confirmed breach',
      ),
      (
        'events.event.approved',
        'events',
        'event',
        false,
        'Pre-publication review passed',
      ),
      (
        'legal_documents.version.announced',
        'legal_documents',
        'legal_document',
        false,
        null,
      ),
      (
        'app_configs.parameter.updated',
        'app_configs',
        'app_parameter',
        false,
        'Pilot review ended',
      ),
    ];
    return [
      for (var i = 0; i < 60; i++)
        () {
          final template = templates[i % templates.length];
          final emergency = i % 6 == 5;
          final system = !emergency && i % 10 == 9;
          final actor = emergency
              ? _emergency
              : system
              ? _system
              : (i.isEven ? _admin : _moderator);
          final hasCase = template.$4;
          return AdminAuditActionEntry(
            entryId: emergency && i == 5
                ? '00000000-0000-4000-8000-0000000000e1'
                : _uuid('00000000', i + 1),
            occurredAt: now.subtract(Duration(hours: 3 * i + 1)),
            actor: actor,
            action: template.$1,
            module: template.$2,
            objectType: template.$3,
            objectId: hasCase ? caseId : _uuid('b0000000', i + 1),
            caseId: hasCase ? caseId : null,
            ruleCode: hasCase ? 'R${i % 17 + 1}' : null,
            reason: system ? null : template.$5,
            evidenceRef: null,
            authorityOrderRef: null,
            details: {'sequence': i + 1, 'result': 'ok'},
            requestId: system ? null : _uuid('d0000000', i + 1),
            entryHash: _hash(i + 1),
          );
        }(),
    ];
  }

  /// 40 access entries, newest first by index.
  static List<AdminAuditAccessEntry> accessEntries(DateTime now) {
    const kinds = [
      AdminAuditAccessKind.profileView,
      AdminAuditAccessKind.caseView,
      AdminAuditAccessKind.dataExport,
      AdminAuditAccessKind.deletion,
      AdminAuditAccessKind.csvExport,
      AdminAuditAccessKind.phoneSearch,
      AdminAuditAccessKind.accessLogView,
    ];
    const objectTypes = [
      'user',
      'report_case',
      'user',
      'user',
      'metrics',
      'user',
      'access_log',
    ];
    return [
      for (var i = 0; i < 40; i++)
        AdminAuditAccessEntry(
          entryId: _uuid('10000000', i + 1),
          occurredAt: now.subtract(Duration(hours: 5 * i + 1)),
          actor: i % 5 == 4 ? _emergency : (i.isEven ? _admin : _moderator),
          accessKind: kinds[i % kinds.length],
          objectType: objectTypes[i % kinds.length],
          objectId: i % kinds.length == 4 || i % kinds.length == 6
              ? null
              : _uuid('b0000000', i + 1),
          reason: i % kinds.length == 6
              ? null
              : 'Handling a data-subject request',
          caseId: i % kinds.length == 1 ? caseId : null,
          purgeAfter: now
              .add(Duration(days: 365 - i))
              .toIso8601String()
              .substring(0, 10),
        ),
    ];
  }
}
