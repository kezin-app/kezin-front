part of 'compliance_home_bloc.dart';

final class ComplianceHomeState extends Equatable {
  const ComplianceHomeState({
    this.status = const StateStatus.initial(),
    this.entries = const [],
  });

  final StateStatus status;

  /// The screens the role sees.
  final List<ComplianceEntry> entries;

  @override
  List<Object?> get props => [status, entries];
}
