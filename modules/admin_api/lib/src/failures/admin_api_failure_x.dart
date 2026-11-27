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
      final body = _errorBody(error.response?.data);
      if (body == null) {
        return RequestFailedFailure(
          source: source,
          details: FailureDetails(statusCode: statusCode),
        );
      }
      final status = statusCode == 0 ? body.statusCode : statusCode;
      return AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: body.errorCode,
        blockedUntil: body.blockedUntil,
        retryAt: body.retryAt,
        details: FailureDetails(statusCode: status, type: body.type),
      );
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return UnknownFailure(
        source: source,
        details: FailureDetails(statusCode: statusCode),
      );
  }
}

typedef _ErrorBody = ({
  int statusCode,
  String errorCode,
  DateTime? blockedUntil,
  DateTime? retryAt,
  FailureType type,
});

/// The error body: parsed strictly as `ErrorResponse`, or, when that fails
/// (an extra key, an unknown `details.type`), read leniently from the raw
/// map as long as `details.error_code` is a string.
_ErrorBody? _errorBody(Object? data) {
  if (data is! Map) return null;
  try {
    final details = ErrorResponse.fromJson(
      Map<String, Object?>.from(data),
    ).details;
    return (
      statusCode: details.statusCode,
      errorCode: details.errorCode,
      blockedUntil: details.blockedUntil,
      retryAt: details.retryAt,
      type: _failureType(details.type),
    );
  } on Object {
    return _lenientErrorBody(data);
  }
}

_ErrorBody? _lenientErrorBody(Map<dynamic, dynamic> data) {
  final details = data['details'];
  if (details is! Map) return null;
  final errorCode = details['error_code'];
  if (errorCode is! String) return null;
  final statusCode = details['status_code'];
  final type = details['type'];
  return (
    statusCode: statusCode is int ? statusCode : 0,
    errorCode: errorCode,
    blockedUntil: _dateTime(details['blocked_until']),
    retryAt: _dateTime(details['retry_at']),
    type:
        ErrorPresentation.values
            .where((value) => value.value == type)
            .map(_failureType)
            .firstOrNull ??
        FailureType.snackbar,
  );
}

DateTime? _dateTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

FailureType _failureType(ErrorPresentation type) => switch (type) {
  ErrorPresentation.snackbar => FailureType.snackbar,
  ErrorPresentation.banner => FailureType.banner,
  ErrorPresentation.inline => FailureType.inline,
  ErrorPresentation.alert => FailureType.alert,
  ErrorPresentation.fullScreen => FailureType.fullScreen,
  ErrorPresentation.silent => FailureType.silent,
};
