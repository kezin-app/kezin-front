import 'dart:async';

import 'package:admin_moderation/src/features/stop_words/domain/analytics/stop_word_events.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListStopWordsParams extends Equatable {
  const ListStopWordsParams({
    this.page = 1,
    this.sortKey = StopWordSortKey.term,
    this.ascending = true,
    this.language,
    this.severity,
  });

  final int page;
  final StopWordSortKey sortKey;
  final bool ascending;
  final StopWordLanguage? language;
  final StopWordSeverity? severity;

  @override
  List<Object?> get props => [page, sortKey, ascending, language, severity];
}

/// Lists the stop words (BRQ-04 S5 step 1, R11) and works out what the
/// signed-in role may do: Support reads only (BRQ-13 4.2). The server stays
/// the authority: a `403` comes back as a failure.
@lazySingleton
class ListStopWordsUseCase extends UseCase<StopWordPage, ListStopWordsParams> {
  ListStopWordsUseCase(this._repository, this._session);

  final StopWordRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StopWordPage> call(ListStopWordsParams params) async {
    final result = await _repository.list(
      page: params.page < 1 ? 1 : params.page,
      sortKey: params.sortKey,
      ascending: params.ascending,
      language: params.language,
      severity: params.severity,
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            StopWordUseCaseEvent.failure(
              'list',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (page) {
        final staff = _session.currentStaff;
        final canEdit = staff != null && staff.role != AdminStaffRole.support;
        unawaited(
          Analytics.track(
            StopWordUseCaseEvent.success(
              'list',
              properties: {'items': page.items.length, 'can_edit': canEdit},
            ),
          ),
        );
        return Right(page.withCanEdit(canEdit: canEdit));
      },
    );
  }
}
