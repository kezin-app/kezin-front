part of 'case_bloc.dart';

final class CaseState extends Equatable {
  const CaseState({
    this.status = const StateStatus.initial(),
    this.caseId,
    this.opened,
    this.loadedAt,
  });

  final StateStatus status;
  final String? caseId;

  /// The case on screen; it stays while a reload runs or fails.
  final OpenedCase? opened;

  /// When [opened] arrived: the clock the relative deadline texts count from.
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  CaseState copyWith({
    StateStatus? status,
    String? caseId,
    OpenedCase? opened,
    DateTime? loadedAt,
  }) => CaseState(
    status: status ?? this.status,
    caseId: caseId ?? this.caseId,
    opened: opened ?? this.opened,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [status, caseId, opened, loadedAt];
}
