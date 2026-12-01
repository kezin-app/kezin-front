import 'dart:async';

import 'package:admin_moderation/src/features/stop_words/domain/analytics/stop_word_events.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/stop_word_failures.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Edits the term or the severity of a stop word, e.g. after a legitimate
/// text matched (BRQ-04 A15, R11). Something must change; a term is 1 to 100
/// characters and a reason, when given, 5 to 1000; otherwise it is refused
/// before any request as `VALIDATION_ERROR`. A blank reason is not sent.
/// Support is read-only and makes no request. The server audits the change
/// (BRQ-13 R6).
@lazySingleton
class UpdateStopWordUseCase extends UseCase<StopWord, StopWordUpdateRequest> {
  UpdateStopWordUseCase(this._repository, this._session);

  final StopWordRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StopWord> call(StopWordUpdateRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(stopWordRefusal(source, 403, 'FORBIDDEN'));
    }
    final term = params.term?.trim();
    final reason = params.reason?.trim();
    final hasReason = reason != null && reason.isNotEmpty;
    final termInvalid =
        term != null &&
        (term.length < StopWordRules.termMinLength ||
            term.length > StopWordRules.termMaxLength);
    final reasonInvalid =
        hasReason &&
        (reason.length < StopWordRules.reasonMinLength ||
            reason.length > StopWordRules.reasonMaxLength);
    if ((term == null && params.severity == null) ||
        termInvalid ||
        reasonInvalid) {
      return Left(stopWordRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.update(
      StopWordUpdateRequest(
        stopWordId: params.stopWordId,
        term: term,
        severity: params.severity,
        reason: hasReason ? reason : null,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => StopWordUseCaseEvent.failure(
            'update',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => StopWordUseCaseEvent.success('update'),
        ),
      ),
    );
    return result;
  }
}
