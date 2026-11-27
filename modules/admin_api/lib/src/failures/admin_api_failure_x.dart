import 'package:admin_api/gen/api/admin_api.dart';
import 'package:admin_api/src/failures/admin_api_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';

/// Maps an error thrown by the generated client to a [Failure].
extension AdminApiFailureX on Object {
  Failure toAdminApiFailure({required String source}) {
    final error = this;
    return switch (error) {
      DioException() => _fromDioException(error, source),
      FormatException() ||
      TypeError() ||
      ArgumentError() => InvalidResponseFailure(
        source: source,
        details: const FailureDetails(statusCode: 0),
      ),
      _ => UnknownFailure(
        source: source,
        details: const FailureDetails(statusCode: 0),
      ),
    };
  }
}

Failure _fromDioException(DioException error, String source) {
  final statusCode = error.response?.statusCode ?? 0;
  switch (error.type) {
    case DioExceptionType.connectionError:
      return NoConnectionFailure(
        source: source,
        details: const FailureDetails(statusCode: 0),
      );
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return TimeoutFailure(
        source: source,
        details: const FailureDetails(statusCode: 0),
      );
    case DioExceptionType.cancel:
      return Failure.requestCancelled(source);
    case DioExceptionType.badResponse:
      final body = _errorResponse(error.response?.data);
      if (body == null) {
        return RequestFailedFailure(
          source: source,
          details: FailureDetails(statusCode: statusCode),
        );
      }
      final details = body.details;
      return AdminApiFailure(
        source: source,
        statusCode: statusCode == 0 ? details.statusCode : statusCode,
        errorCode: details.errorCode,
        blockedUntil: details.blockedUntil,
        retryAt: details.retryAt,
        details: FailureDetails(
          statusCode: statusCode == 0 ? details.statusCode : statusCode,
          type: _failureType(details.type),
        ),
      );
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return UnknownFailure(
        source: source,
        details: FailureDetails(statusCode: statusCode),
      );
  }
}

ErrorResponse? _errorResponse(Object? data) {
  if (data is! Map) return null;
  try {
    return ErrorResponse.fromJson(Map<String, Object?>.from(data));
  } on Object {
    return null;
  }
}

FailureType _failureType(ErrorPresentation type) => switch (type) {
  ErrorPresentation.snackbar => FailureType.snackbar,
  ErrorPresentation.banner => FailureType.banner,
  ErrorPresentation.inline => FailureType.inline,
  ErrorPresentation.alert => FailureType.alert,
  ErrorPresentation.fullScreen => FailureType.fullScreen,
  ErrorPresentation.silent => FailureType.silent,
};
