part of 'case_age_check_bloc.dart';

sealed class CaseAgeCheckEvent extends Equatable {
  const CaseAgeCheckEvent();

  @override
  List<Object?> get props => const [];
}

/// Record the outcome of the age check in [request].
final class CaseAgeCheckSubmittedEvent extends CaseAgeCheckEvent {
  const CaseAgeCheckSubmittedEvent(this.request);

  final AgeCheckRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class CaseAgeCheckResetEvent extends CaseAgeCheckEvent {
  const CaseAgeCheckResetEvent();
}
