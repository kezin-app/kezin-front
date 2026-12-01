import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/apply_staff_account_action_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class StaffAccountActionBloc
    extends UserMutationBloc<StaffAccountActionParams, StaffActionOutcome> {
  StaffAccountActionBloc(ApplyStaffAccountActionUseCase super.useCase);
}
