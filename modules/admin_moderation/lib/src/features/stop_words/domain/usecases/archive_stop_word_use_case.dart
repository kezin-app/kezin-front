import 'dart:async';

import 'package:admin_moderation/src/features/stop_words/domain/analytics/stop_word_events.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/stop_word_failures.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Removes a term from screening with a reason of 5 to 1000 characters
/// (BRQ-04 A15, R11). The removal is soft and audited by the server with the
/// reason (BRQ-13 R6); a reason outside the limits is refused before any
/// request as `VALIDATION_ERROR`. Support is read-only and makes no request.
@lazySingleton
class ArchiveStopWordUseCase extends UseCase<StopWord, StopWordArchiveRequest> {
  ArchiveStopWordUseCase(this._repository, this._session);

  final StopWordRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StopWord> call(StopWordArchiveRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(stopWordRefusal(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (reason.length < StopWordRules.reasonMinLength ||
        reason.length > StopWordRules.reasonMaxLength) {
      return Left(stopWordRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.archive(
      StopWordArchiveRequest(
        stopWordId: params.stopWordId,
        reason: reason,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => StopWordUseCaseEvent.failure(
            'archive',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => StopWordUseCaseEvent.success('archive'),
        ),
      ),
    );
    return result;
  }
}
