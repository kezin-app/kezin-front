import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/get_session_end_reason_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';

class MockGetSessionEndReasonUseCase extends Mock
    implements GetSessionEndReasonUseCase {}

/// A [GetSessionEndReasonUseCase] answering [reason] (none by default).
MockGetSessionEndReasonUseCase sessionEndReasonUseCase([
  StaffSessionEndReason? reason,
]) {
  final useCase = MockGetSessionEndReasonUseCase();
  when(() => useCase(const NoParams())).thenAnswer((_) async => Right(reason));
  return useCase;
}
