part of 'legal_version_bloc.dart';

final class LegalVersionState extends Equatable {
  const LegalVersionState({
    this.status = const StateStatus.initial(),
    this.document,
  });

  final StateStatus status;

  /// The version with its texts; it stays while a reload runs or fails.
  final LegalDocument? document;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, document];
}
