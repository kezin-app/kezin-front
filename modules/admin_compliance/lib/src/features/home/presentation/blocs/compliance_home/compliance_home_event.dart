part of 'compliance_home_bloc.dart';

sealed class ComplianceHomeEvent extends Equatable {
  const ComplianceHomeEvent();

  @override
  List<Object?> get props => const [];
}

final class ComplianceHomeStartedEvent extends ComplianceHomeEvent {
  const ComplianceHomeStartedEvent();
}
