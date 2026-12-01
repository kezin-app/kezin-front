import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/domain/usecases/list_account_deletions_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@injectable
class AccountDeletionsBloc extends UserListBloc<AccountDeletionPage> {
  AccountDeletionsBloc(this._listAccountDeletionsUseCase);

  final ListAccountDeletionsUseCase _listAccountDeletionsUseCase;

  @override
  Future<Either<Failure, AccountDeletionPage>> fetch({
    required int page,
    String? scope,
  }) => _listAccountDeletionsUseCase(page);
}
