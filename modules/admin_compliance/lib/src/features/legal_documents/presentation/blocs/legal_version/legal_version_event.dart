part of 'legal_version_bloc.dart';

sealed class LegalVersionEvent extends Equatable {
  const LegalVersionEvent();

  @override
  List<Object?> get props => const [];
}

/// Read the version with the given id.
final class LegalVersionStartedEvent extends LegalVersionEvent {
  const LegalVersionStartedEvent(this.versionId);

  final String versionId;

  @override
  List<Object?> get props => [versionId];
}

/// Read the version again (after a text was saved or the version moved on).
final class LegalVersionRefreshedEvent extends LegalVersionEvent {
  const LegalVersionRefreshedEvent();
}
