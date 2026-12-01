import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:core/core.dart';

/// The form was refused before any request: the fields and why.
final class PlaceFormInvalidFailure extends Failure {
  const PlaceFormInvalidFailure({required super.source, required this.issues});

  final List<PlaceFormIssue> issues;

  @override
  List<Object?> get props => [...super.props, issues];
}
