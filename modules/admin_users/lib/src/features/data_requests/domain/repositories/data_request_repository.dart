import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:core/core.dart';

abstract class DataRequestRepository {
  /// `admin_users_list_data_subject_requests`, newest first.
  FutureEither<DataRequestPage> list(ListDataRequestsParams params);

  /// `admin_users_create_data_subject_request`: the server sends the code
  /// to the registered phone.
  FutureEither<DataRequest> create(CreateDataRequestParams params);

  /// `admin_users_verify_data_subject_request`.
  FutureEither<DataRequest> verify(VerifyDataRequestParams params);

  /// `admin_users_execute_data_subject_request`.
  FutureEither<DataRequest> execute(ExecuteDataRequestParams params);
}
