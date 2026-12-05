import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as api;
import 'package:client_safety/src/features/reports/data/datasources/reports_remote_data_source.dart';
import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:client_safety/src/features/reports/domain/repositories/reports_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: ReportsRepository)
class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._remote);

  final ReportsRemoteDataSource _remote;

  static api.ReportTargetType _type(ReportTargetKind kind) => switch (kind) {
    ReportTargetKind.event => api.ReportTargetType.event,
    ReportTargetKind.user => api.ReportTargetType.user,
    ReportTargetKind.avatar => api.ReportTargetType.avatar,
    ReportTargetKind.coverPhoto => api.ReportTargetType.coverPhoto,
    ReportTargetKind.photo => api.ReportTargetType.photo,
    ReportTargetKind.message => api.ReportTargetType.message,
    ReportTargetKind.platform => api.ReportTargetType.platform,
  };

  static String _isoDate(DateTime date) => [
    date.year.toString().padLeft(4, '0'),
    date.month.toString().padLeft(2, '0'),
    date.day.toString().padLeft(2, '0'),
  ].join('-');

  @override
  FutureEither<List<ReportCategory>> categories(ReportTargetKind kind) =>
      _run('categories', () async {
        final page = await _remote.categories(_type(kind));
        return [
          for (final item in page.items)
            ReportCategory(
              code: item.code.value,
              label: item.label,
              showsEmergencyHint: item.showsEmergencyHint,
              allowsImageRightsClaim: item.allowsImageRightsClaim,
            ),
        ];
      });

  @override
  FutureEither<ReportReceipt> create(
    ReportDraft draft,
    List<String> evidenceMediaIds,
  ) => _run('create', () async {
    final date = draft.offlineDate;
    final response = await _remote.create(
      idempotencyKey: draft.idempotencyKey,
      body: api.ReportCreateRequest(
        targetType: _type(draft.kind),
        targetId: draft.targetId,
        category: api.ReportCategoryCode.fromJson(draft.categoryCode),
        description: draft.description,
        evidenceMediaIds: evidenceMediaIds,
        happenedOffline: draft.happenedOffline,
        offlineDate: draft.happenedOffline && date != null
            ? _isoDate(date)
            : null,
        contactAllowed: draft.contactAllowed,
        isDepictedPerson: draft.isDepictedPerson,
      ),
    );
    return ReportReceipt(
      caseId: response.caseId,
      caseNumber: response.caseNumber,
      dueAt: response.dueAt,
      isExisting: response.isExisting,
    );
  });

  @override
  FutureEither<ReportCase> getCase(String caseId) => _run('case', () async {
    final response = await _remote.getCase(caseId);
    final reply = response.reply;
    return ReportCase(
      caseId: response.caseId,
      caseNumber: response.caseNumber,
      targetTitle: response.target.title,
      categoryLabel: response.category.label,
      description: response.description,
      status: response.status.value,
      createdAt: response.createdAt,
      dueAt: response.dueAt,
      timeline: [
        for (final entry in response.timeline)
          ReportCaseStep(status: entry.status.value, at: entry.occurredAt),
      ]..sort((a, b) => a.at.compareTo(b.at)),
      reply: reply == null
          ? null
          : ReportCaseReply(
              text: reply.text,
              repliedAt: reply.repliedAt,
              outcome: reply.outcome?.value,
              appealOutcome: reply.appealOutcome?.value,
            ),
      canAppeal: response.canAppeal,
      appealUntil: response.appealUntil,
      appealOfTitle: response.appealOf?.title,
    );
  });

  @override
  FutureEither<ModerationDecision> getDecision(String decisionId) =>
      _run('decision', () async {
        final response = await _remote.getDecision(decisionId);
        return ModerationDecision(
          decisionId: response.moderationActionId,
          title: response.title,
          ruleTitle: response.rule.title,
          ruleCode: response.rule.code,
          facts: response.facts,
          decidedAt: response.decidedAt,
          endsAt: response.endsAt,
          canAppeal: response.canAppeal,
          appealUntil: response.appealUntil,
        );
      });

  @override
  FutureEither<AutomatedDecision> getAutomatedDecision(String decisionId) =>
      _run('automated_decision', () async {
        final response = await _remote.getAutomatedDecision(decisionId);
        final metric = response.metric;
        return AutomatedDecision(
          decisionId: response.automatedDecisionId,
          title: response.title,
          explanation: response.explanation,
          metricLabel: metric?.label,
          comparisonText: metric?.comparisonText,
          howToLift: response.howToLift,
          appliedAt: response.appliedAt,
          endsAt: response.endsAt,
          isLifted: response.status == api.ReportAutomatedDecisionStatus.lifted,
          liftedAt: response.liftedAt,
          canAppeal: response.canAppeal,
          appealCaseId: response.appealCaseId,
          appealStatus: response.appealStatus?.value,
          appealOutcome: response.appealOutcome?.value,
        );
      });

  @override
  FutureEither<ReportReceipt> createAppeal(AppealDraft draft) =>
      _run('appeal', () async {
        final text = draft.description?.trim();
        final response = await _remote.createAppeal(
          idempotencyKey: draft.idempotencyKey,
          body: api.ReportAppealCreateRequest(
            subjectType: switch (draft.subject) {
              AppealSubject.caseReply => api.ReportAppealSubjectType.caseReply,
              AppealSubject.moderationDecision =>
                api.ReportAppealSubjectType.moderationDecision,
              AppealSubject.automatedDecision =>
                api.ReportAppealSubjectType.automatedDecision,
            },
            subjectId: draft.subjectId,
            description: text == null || text.isEmpty ? null : text,
            evidenceMediaIds: const [],
          ),
        );
        return ReportReceipt(
          caseId: response.caseId,
          caseNumber: response.caseNumber,
          dueAt: response.dueAt,
          isExisting: response.isExisting,
        );
      });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
