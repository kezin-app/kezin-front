import 'package:admin_moderation/src/common/domain/repositories/case_lookup_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class FindCaseByNumberParams extends Equatable {
  const FindCaseByNumberParams(this.caseNumber);

  /// As staff typed it.
  final String caseNumber;

  @override
  List<Object?> get props => [caseNumber];
}

/// Finds the case with a number (BRQ-13 S1 step 2): the way to an answered
/// or closed case, which the queue no longer lists. Answers with the case
/// id, or null when no case has the number. Spaces and letter case do not
/// matter, and text the server refuses as a case number finds nothing.
@lazySingleton
class FindCaseByNumberUseCase extends UseCase<String?, FindCaseByNumberParams> {
  FindCaseByNumberUseCase(this._repository);

  final CaseLookupRepository _repository;

  @override
  FutureEither<String?> call(FindCaseByNumberParams params) async {
    final number = params.caseNumber.replaceAll(' ', '').toUpperCase();
    if (number.isEmpty) return const Right(null);
    final result = await _repository.findCaseId(number);
    return result.fold(
      (failure) => failure.details?.statusCode == 422
          ? const Right(null)
          : Left(failure),
      Right.new,
    );
  }
}
