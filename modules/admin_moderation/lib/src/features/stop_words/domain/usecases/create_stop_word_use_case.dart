import 'dart:async';

import 'package:admin_moderation/src/features/stop_words/domain/analytics/stop_word_events.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/stop_word_failures.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Adds a term to the stop-word list with its severity (BRQ-04 S5 steps 2-3,
/// R11). The term is trimmed and must be 1 to 100 characters; otherwise it is
/// refused before any request as `VALIDATION_ERROR`. Support is read-only:
/// with that role (or nobody signed in) it makes no request and fails as
/// forbidden. The server audits the change (BRQ-04 A15, BRQ-13 R6).
@lazySingleton
class CreateStopWordUseCase extends UseCase<StopWord, StopWordCreateRequest> {
  CreateStopWordUseCase(this._repository, this._session);

  final StopWordRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StopWord> call(StopWordCreateRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(stopWordRefusal(source, 403, 'FORBIDDEN'));
    }
    final term = params.term.trim();
    if (term.length < StopWordRules.termMinLength ||
        term.length > StopWordRules.termMaxLength) {
      return Left(stopWordRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.create(
      StopWordCreateRequest(
        term: term,
        language: params.language,
        severity: params.severity,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => StopWordUseCaseEvent.failure(
            'create',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => StopWordUseCaseEvent.success(
            'create',
            properties: {
              'language': params.language.name,
              'severity': params.severity.name,
            },
          ),
        ),
      ),
    );
    return result;
  }
}
