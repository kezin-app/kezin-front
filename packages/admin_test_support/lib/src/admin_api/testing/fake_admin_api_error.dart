import 'package:admin_api/gen/api/admin_api.dart';
import 'package:dio/dio.dart';

/// What the generated client throws for an error status: a bad-response
/// `DioException` with an `ErrorResponse` JSON body.
DioException fakeAdminApiError({
  required String path,
  required int statusCode,
  required String errorCode,
  String method = 'GET',
  DateTime? retryAt,
}) {
  final request = RequestOptions(path: path, method: method);
  final body = ErrorResponse(
    message: errorCode,
    code: statusCode,
    details: ErrorDetails(
      type: ErrorPresentation.banner,
      statusCode: statusCode,
      errorCode: errorCode,
      retryAt: retryAt,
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
