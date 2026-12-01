import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/execute_data_request_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class DataRequestExecuteBloc
    extends UserMutationBloc<ExecuteDataRequestParams, DataRequest> {
  DataRequestExecuteBloc(ExecuteDataRequestUseCase super.useCase);
}
