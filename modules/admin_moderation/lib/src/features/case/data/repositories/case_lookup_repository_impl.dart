import 'package:admin_moderation/src/common/domain/repositories/case_lookup_repository.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CaseLookupRepository)
class CaseLookupRepositoryImpl implements CaseLookupRepository {
  CaseLookupRepositoryImpl(this._repository);

  final CaseRepository _repository;

  @override
  FutureEither<String?> findCaseId(String caseNumber) async {
    final result = await _repository.listCases(
      query: CaseListQuery.number(caseNumber),
      page: 1,
    );
    return result.map((page) => page.items.firstOrNull?.caseId);
  }
}
