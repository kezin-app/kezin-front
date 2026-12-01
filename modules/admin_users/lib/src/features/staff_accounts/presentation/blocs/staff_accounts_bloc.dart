import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/list_staff_accounts_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@injectable
class StaffAccountsBloc extends UserListBloc<OpenedStaffAccounts> {
  StaffAccountsBloc(this._listStaffAccountsUseCase);

  final ListStaffAccountsUseCase _listStaffAccountsUseCase;

  @override
  Future<Either<Failure, OpenedStaffAccounts>> fetch({
    required int page,
    String? scope,
  }) => _listStaffAccountsUseCase(page);
}
