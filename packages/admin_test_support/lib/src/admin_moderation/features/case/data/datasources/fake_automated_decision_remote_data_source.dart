// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/automated_decision_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_reports_list_automated_decisions` until the
/// reports backend exists. Every user has three decisions, newest first:
/// auto-hide of an event, an invitation cooldown and Approval-only joining
/// (BRQ-11 S4, R7), each with the metric that crossed its threshold. A
/// decision lifted in [FakeAppeals] (by an upheld appeal or by the
/// `lift_automated_decision` action) shows lifted with its time and reason.
class FakeAutomatedDecisionRemoteDataSource
    implements AutomatedDecisionRemoteDataSource {
  FakeAutomatedDecisionRemoteDataSource(FakeAppeals appeals)
    : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        appeals: appeals,
      );

  @visibleForTesting
  FakeAutomatedDecisionRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
    FakeAppeals? appeals,
  }) : _appeals = appeals ?? FakeAppeals();

  final DateTime Function() _now;
  final Duration delay;
  final FakeAppeals _appeals;

  static const listOp = 'moderation_automated_decisions.list';

  @override
  Future<AdminReportAutomatedDecisionPageResponse> listForUser(
    String userId,
  ) async {
    await FakeCallControl.instance.enter(listOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final now = _now().toUtc();
    final items = [
      _decision(
        userId,
        3,
        type: AdminReportAutomatedDecisionDecisionType.eventAutoHide,
        subjectId: 'fake-target-$userId-event',
        metricName: 'event_reports',
        value: 3,
        threshold: 3,
        unit: AdminReportAutomatedDecisionUnit.count,
        appliedAt: now.subtract(const Duration(days: 1)),
        endsAt: null,
      ),
      _decision(
        userId,
        2,
        type: AdminReportAutomatedDecisionDecisionType.invitationCooldown,
        metricName: 'invitation_reports_30d',
        value: 4,
        threshold: 3,
        unit: AdminReportAutomatedDecisionUnit.count,
        appliedAt: now.subtract(const Duration(days: 2)),
        endsAt: now.add(const Duration(days: 5)),
      ),
      _decision(
        userId,
        1,
        type: AdminReportAutomatedDecisionDecisionType.approvalOnlyJoining,
        metricName: 'no_show_share',
        value: 35,
        threshold: 30,
        unit: AdminReportAutomatedDecisionUnit.percent,
        appliedAt: now.subtract(const Duration(days: 5)),
        endsAt: now.add(const Duration(days: 25)),
      ),
    ];
    return AdminReportAutomatedDecisionPageResponse(
      items: items,
      pagination: PaginationMeta(
        page: 1,
        limit: AutomatedDecisionRemoteDataSourceImpl.limit,
        totalItems: items.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  AdminReportAutomatedDecision _decision(
    String userId,
    int index, {
    required AdminReportAutomatedDecisionDecisionType type,
    required String metricName,
    required int value,
    required int threshold,
    required AdminReportAutomatedDecisionUnit unit,
    required DateTime appliedAt,
    required DateTime? endsAt,
    String? subjectId,
  }) {
    final id = FakeAppeals.automatedIdOf(userId, index);
    final lift = _appeals.liftOf(id);
    return AdminReportAutomatedDecision(
      automatedDecisionId: id,
      userId: userId,
      decisionType: type,
      subjectId: subjectId,
      metricName: metricName,
      metricValue: value,
      threshold: threshold,
      unit: unit,
      status: lift == null
          ? AdminReportAutomatedDecisionStatus.applied
          : AdminReportAutomatedDecisionStatus.lifted,
      appliedAt: appliedAt,
      endsAt: endsAt,
      liftedAt: lift?.liftedAt,
      liftReason: lift?.reason,
    );
  }
}
