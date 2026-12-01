import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// What one add, edit or remove request left behind; shared by the three
/// blocs of the stop-word dialogs.
final class StopWordMutationState extends Equatable {
  const StopWordMutationState({
    this.status = const StateStatus.initial(),
    this.saved,
  });

  final StateStatus status;

  /// The term the last successful request returned.
  final StopWord? saved;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, saved];
}
