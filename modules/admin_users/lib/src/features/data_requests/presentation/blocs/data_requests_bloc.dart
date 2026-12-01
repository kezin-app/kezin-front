import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/list_data_requests_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The requests of one user (the list's scope is the user id).
@injectable
class DataRequestsBloc extends UserListBloc<OpenedDataRequests> {
  DataRequestsBloc(this._listDataRequestsUseCase);

  final ListDataRequestsUseCase _listDataRequestsUseCase;

  @override
  Future<Either<Failure, OpenedDataRequests>> fetch({
    required int page,
    String? scope,
  }) => _listDataRequestsUseCase(
    ListDataRequestsParams(userId: scope ?? '', page: page),
  );
}
