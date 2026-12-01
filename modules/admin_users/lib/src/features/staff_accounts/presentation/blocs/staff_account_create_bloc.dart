import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/create_staff_account_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class StaffAccountCreateBloc
    extends UserMutationBloc<CreateStaffAccountParams, StaffAccountCreated> {
  StaffAccountCreateBloc(CreateStaffAccountUseCase super.useCase);
}
