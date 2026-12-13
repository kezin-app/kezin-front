import 'package:core/core.dart';

/// The fields of a new staff account that were refused before any request.
final class StaffAccountInputFailure extends Failure {
  const StaffAccountInputFailure({
    required super.source,
    required this.invalidEmail,
    required this.invalidName,
  });

  final bool invalidEmail;
  final bool invalidName;

  @override
  List<Object?> get props => [...super.props, invalidEmail, invalidName];
}
