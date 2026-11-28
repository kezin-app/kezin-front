import 'package:admin_api/admin_api.dart';
import 'package:dio/dio.dart';

/// What the generated client throws for an error status: a bad-response
/// `DioException` with an `ErrorResponse` JSON body.
DioException fakeAdminApiError({
  required String path,
  required String method,
  required int statusCode,
  required String errorCode,
}) {
  final request = RequestOptions(path: path, method: method);
  final body = ErrorResponse(
    message: errorCode,
    code: statusCode,
    details: ErrorDetails(
      type: ErrorPresentation.banner,
      statusCode: statusCode,
      errorCode: errorCode,
    ),
  );
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: body.toJson(),
    ),
  );
}
