import 'package:core/core.dart';

/// Analytics of the age review use cases. Anonymous and aggregated: no staff
/// or review identifiers, no dates of birth (project rule 3).
final class AgeReviewUseCaseEvent extends AnalyticsEvent {
  const AgeReviewUseCaseEvent({required super.name, super.properties});

  factory AgeReviewUseCaseEvent.success(
    String useCase, {
    Map<String, dynamic>? properties,
  }) => AgeReviewUseCaseEvent(
    name: 'admin_age_review_${useCase}_usecase_success',
    properties: properties,
  );

  factory AgeReviewUseCaseEvent.failure(
    String useCase, {
    required Map<String, dynamic> properties,
  }) => AgeReviewUseCaseEvent(
    name: 'admin_age_review_${useCase}_usecase_failure',
    properties: properties,
  );
}
