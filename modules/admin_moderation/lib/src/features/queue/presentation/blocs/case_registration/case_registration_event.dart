part of 'case_registration_bloc.dart';

sealed class CaseRegistrationEvent extends Equatable {
  const CaseRegistrationEvent();

  @override
  List<Object?> get props => const [];
}

/// Register the case in [registration].
final class CaseRegistrationSubmittedEvent extends CaseRegistrationEvent {
  const CaseRegistrationSubmittedEvent(this.registration);

  final CaseRegistration registration;

  @override
  List<Object?> get props => [registration];
}
