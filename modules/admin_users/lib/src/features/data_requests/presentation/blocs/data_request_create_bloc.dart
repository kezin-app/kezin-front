import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/create_data_request_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class DataRequestCreateBloc
    extends UserMutationBloc<CreateDataRequestParams, DataRequest> {
  DataRequestCreateBloc(CreateDataRequestUseCase super.useCase);
}
