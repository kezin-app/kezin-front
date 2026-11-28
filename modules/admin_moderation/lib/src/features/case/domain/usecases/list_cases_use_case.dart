import 'dart:async';

import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListCasesParams extends Equatable {
  const ListCasesParams({
    required this.query,
    this.page = 1,
    this.excludeCaseId,
  });

  final CaseListQuery query;

  /// 1-based.
  final int page;

  /// The case the list is shown in: it is not its own prior case.
  final String? excludeCaseId;

  @override
  List<Object?> get props => [query, page, excludeCaseId];
}

/// Lists cases: the members of a case group (BRQ-13 A3, S9 step 2) or the
/// prior cases of a reporter or of a target's owner (S1 step 3), 20 a page,
/// in the server's order. The case the list is shown in is left out of its
/// own prior cases and from the count.
@lazySingleton
class ListCasesUseCase extends UseCase<CaseListPage, ListCasesParams> {
  ListCasesUseCase(this._repository);

  final CaseRepository _repository;

  @override
  FutureEither<CaseListPage> call(ListCasesParams params) async {
    final result = await _repository.listCases(
      query: params.query,
      page: params.page < 1 ? 1 : params.page,
    );
    return result
        .map((page) {
          final excluded = params.excludeCaseId;
          final items = [
            for (final item in page.items)
              if (item.caseId != excluded) item,
          ];
          final removed = page.items.length - items.length;
          unawaited(
            Analytics.track(
              CaseUseCaseEvent.success(
                'list',
                properties: {'items': items.length},
              ),
            ),
          );
          return CaseListPage(
            items: items,
            page: page.page,
            totalPages: page.totalPages,
            totalItems: page.totalItems - removed,
          );
        })
        .leftMap((failure) {
          unawaited(
            Analytics.track(
              CaseUseCaseEvent.failure(
                'list',
                properties: {
                  AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                  AnalyticsPropertyKeys.failureSource: failure.source,
                },
              ),
            ),
          );
          return failure;
        });
  }
}
