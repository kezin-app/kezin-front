part of 'appeal_templates_bloc.dart';

sealed class AppealTemplatesEvent extends Equatable {
  const AppealTemplatesEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the appeal reply templates unless they are loaded.
final class AppealTemplatesRequestedEvent extends AppealTemplatesEvent {
  const AppealTemplatesRequestedEvent();
}
