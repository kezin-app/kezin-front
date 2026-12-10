import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:flutter/foundation.dart';

/// The in-memory state the fake users servers share, so a legal hold placed
/// on a profile shows on the deletions list and a deletion started from a
/// data-subject request shows there too (BRQ-13 A11, R8). Stand-in for the
/// users backend until it exists.
class FakeUsersStore {
  FakeUsersStore() : this.withClock(DateTime.now);

  FakeUsersStore.withClock(this._now);

  final DateTime Function() _now;

  Map<String, List<AdminLegalHoldResponse>>? _holds;
  List<AdminAccountDeletion>? _deletions;
  Map<String, AdminUserCommercialBadgeResponse>? _badges;
  var _sequence = 0;

  static const _admin = AdminStaffRef(
    userId: 'staff-1',
    displayName: 'Admin A.',
    role: AdminUserRole.admin,
  );

  /// The holds of [userId], newest first. User 7 has an active hold and user
  /// 18 one for an open complaint.
  List<AdminLegalHoldResponse> holdsOf(String userId) {
    final all = _holds ??= {
      FakeUserSeed.idOf(7): [_seedHold(7, 'Authority request', 9)],
      FakeUserSeed.idOf(18): [_seedHold(18, 'Open complaint', 4)],
    };
    return all.putIfAbsent(userId, () => []);
  }

  AdminLegalHoldResponse _seedHold(int number, String reason, int days) =>
      AdminLegalHoldResponse(
        holdId: 'hold-$number',
        userId: FakeUserSeed.idOf(number),
        reason: reason,
        caseId: null,
        placedBy: _admin,
        placedAt: _now().toUtc().subtract(Duration(days: days)),
        releasedAt: null,
        releasedBy: null,
      );

  AdminLegalHoldResponse placeHold(
    String userId,
    String reason,
    AdminStaffRef by, {
    String? caseId,
  }) {
    final hold = AdminLegalHoldResponse(
      holdId: 'hold-new-${++_sequence}',
      userId: userId,
      reason: reason,
      caseId: caseId,
      placedBy: by,
      placedAt: _now().toUtc(),
      releasedAt: null,
      releasedBy: null,
    );
    holdsOf(userId).insert(0, hold);
    return hold;
  }

  /// Null when the user has no such hold.
  AdminLegalHoldResponse? releaseHold(
    String userId,
    String holdId,
    AdminStaffRef by,
  ) {
    final holds = holdsOf(userId);
    final index = holds.indexWhere((h) => h.holdId == holdId);
    if (index < 0) return null;
    final old = holds[index];
    if (old.releasedAt != null) return old;
    final released = AdminLegalHoldResponse(
      holdId: old.holdId,
      userId: old.userId,
      reason: old.reason,
      caseId: old.caseId,
      placedBy: old.placedBy,
      placedAt: old.placedAt,
      releasedAt: _now().toUtc(),
      releasedBy: by,
    );
    holds[index] = released;
    return released;
  }

  /// The deletion jobs as the server would answer: a job that is not
  /// completed and whose user has an active hold is `partially_held` with
  /// the held scopes; `due_soon` is true within two days of the due date.
  List<AdminAccountDeletion> deletions() {
    final now = _now().toUtc();
    final base = _deletions ??= _seedDeletions(now);
    return [
      for (final job in base)
        if (job.status == AdminAccountDeletionStatus.completed)
          job
        else
          _withHolds(job, now),
    ];
  }

  AdminAccountDeletion _withHolds(AdminAccountDeletion job, DateTime now) {
    final active = [
      for (final hold in holdsOf(job.userId))
        if (hold.releasedAt == null) hold,
    ];
    final due = DateTime.tryParse(job.dueOn);
    final soon =
        due != null &&
        due.difference(DateTime.utc(now.year, now.month, now.day)).inDays <= 2;
    return AdminAccountDeletion(
      deletionId: job.deletionId,
      userId: job.userId,
      source: job.source,
      reason: job.reason,
      status: active.isEmpty
          ? job.status
          : AdminAccountDeletionStatus.partiallyHeld,
      requestedAt: job.requestedAt,
      verifiedAt: job.verifiedAt,
      signInBlockedAt: job.signInBlockedAt,
      dueOn: job.dueOn,
      dueSoon: soon,
      completedAt: null,
      heldScopes: [
        for (final hold in active)
          AdminAccountDeletionHeldScope(
            scope: hold.caseId == null ? 'user_data' : 'case_data',
            reason: hold.reason,
            caseId: hold.caseId,
          ),
      ],
      executedBy: job.executedBy,
    );
  }

  /// Replaces the deletion jobs (a test of the empty monitor passes `[]`).
  @visibleForTesting
  void seedDeletions(List<AdminAccountDeletion> jobs) => _deletions = [...jobs];

  /// Starts a staff deletion for a data-subject request (sign-in blocked at
  /// once) and returns its id.
  String startDeletion(String userId, String dueOn, AdminStaffRef by) {
    final now = _now().toUtc();
    final jobs = _deletions ??= _seedDeletions(now);
    final id = 'deletion-new-${++_sequence}';
    jobs.add(
      AdminAccountDeletion(
        deletionId: id,
        userId: userId,
        source: AdminAccountDeletionSource.staff,
        reason: AdminAccountDeletionReason.dataSubjectRequest,
        status: AdminAccountDeletionStatus.signInBlocked,
        requestedAt: now,
        verifiedAt: now,
        signInBlockedAt: now,
        dueOn: dueOn,
        dueSoon: false,
        completedAt: null,
        heldScopes: const [],
        executedBy: by,
      ),
    );
    return id;
  }

  List<AdminAccountDeletion> _seedDeletions(DateTime now) {
    String day(int offset) {
      final d = now.add(Duration(days: offset));
      return '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }

    AdminAccountDeletion job(
      String id,
      int number, {
      required AdminAccountDeletionSource source,
      required AdminAccountDeletionReason reason,
      required AdminAccountDeletionStatus status,
      required int dueIn,
    }) => AdminAccountDeletion(
      deletionId: id,
      userId: FakeUserSeed.idOf(number),
      source: source,
      reason: reason,
      status: status,
      requestedAt: now.subtract(const Duration(days: 12)),
      verifiedAt: status == AdminAccountDeletionStatus.requested
          ? null
          : now.subtract(const Duration(days: 12)),
      signInBlockedAt: status == AdminAccountDeletionStatus.requested
          ? null
          : now.subtract(const Duration(days: 12)),
      dueOn: day(dueIn),
      dueSoon: false,
      completedAt: status == AdminAccountDeletionStatus.completed
          ? now.subtract(const Duration(days: 2))
          : null,
      heldScopes: const [],
      executedBy: source == AdminAccountDeletionSource.staff ? _admin : null,
    );

    return [
      job(
        'deletion-overdue',
        15,
        source: AdminAccountDeletionSource.staff,
        reason: AdminAccountDeletionReason.dataSubjectRequest,
        status: AdminAccountDeletionStatus.signInBlocked,
        dueIn: -1,
      ),
      job(
        'deletion-held',
        18,
        source: AdminAccountDeletionSource.staff,
        reason: AdminAccountDeletionReason.dataSubjectRequest,
        status: AdminAccountDeletionStatus.signInBlocked,
        dueIn: 5,
      ),
      job(
        'deletion-user',
        10,
        source: AdminAccountDeletionSource.user,
        reason: AdminAccountDeletionReason.userRequest,
        status: AdminAccountDeletionStatus.requested,
        dueIn: 10,
      ),
      job(
        'deletion-under-age',
        20,
        source: AdminAccountDeletionSource.staff,
        reason: AdminAccountDeletionReason.underAge,
        status: AdminAccountDeletionStatus.requested,
        dueIn: 13,
      ),
      job(
        'deletion-done',
        25,
        source: AdminAccountDeletionSource.user,
        reason: AdminAccountDeletionReason.consentWithdrawn,
        status: AdminAccountDeletionStatus.completed,
        dueIn: -3,
      ),
    ];
  }

  /// The Commercial badge of [userId]; user 3 carries one set by the user.
  AdminUserCommercialBadgeResponse badgeOf(String userId) =>
      _badgeMap[userId] ??
      AdminUserCommercialBadgeResponse(
        userId: userId,
        isCommercial: false,
        commercialSetBy: null,
        commercialSetAt: null,
      );

  Map<String, AdminUserCommercialBadgeResponse> get _badgeMap => _badges ??= {
    FakeUserSeed.idOf(3): AdminUserCommercialBadgeResponse(
      userId: FakeUserSeed.idOf(3),
      isCommercial: true,
      commercialSetBy: AdminUserCommercialBadgeResponseCommercialSetBy.user,
      commercialSetAt: _now().toUtc().subtract(const Duration(days: 30)),
    ),
  };

  AdminUserCommercialBadgeResponse setBadge(
    String userId, {
    required bool isCommercial,
  }) {
    final next = AdminUserCommercialBadgeResponse(
      userId: userId,
      isCommercial: isCommercial,
      commercialSetBy: isCommercial
          ? AdminUserCommercialBadgeResponseCommercialSetBy.moderator
          : null,
      commercialSetAt: isCommercial ? _now().toUtc() : null,
    );
    _badgeMap[userId] = next;
    return next;
  }
}
