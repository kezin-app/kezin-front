part of 'parameters_bloc.dart';

sealed class ParametersEvent extends Equatable {
  const ParametersEvent();

  @override
  List<Object?> get props => const [];
}

final class ParametersStartedEvent extends ParametersEvent {
  const ParametersStartedEvent();
}

/// Read the current page again.
final class ParametersRefreshedEvent extends ParametersEvent {
  const ParametersRefreshedEvent();
}

final class ParametersPageChangedEvent extends ParametersEvent {
  const ParametersPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}
