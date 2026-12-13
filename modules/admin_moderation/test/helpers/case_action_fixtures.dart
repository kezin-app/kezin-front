import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_user_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_action_access_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockApplyUserAction extends Mock implements ApplyUserActionUseCase {}

class _MockActionAccess extends Mock implements GetActionAccessUseCase {}

/// The action bloc of a case page: only the action on a case is used there.
CaseActionBloc caseActionBloc(ApplyActionUseCase apply) =>
    CaseActionBloc(apply, _MockApplyUserAction(), _MockActionAccess());
