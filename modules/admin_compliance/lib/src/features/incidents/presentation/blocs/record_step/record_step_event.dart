part of 'record_step_bloc.dart';

sealed class RecordStepEvent extends Equatable {
  const RecordStepEvent();

  @override
  List<Object?> get props => const [];
}

final class RecordStepSubmittedEvent extends RecordStepEvent {
  const RecordStepSubmittedEvent({
    required this.incidentId,
    required this.request,
  });

  final String incidentId;
  final RecordStepRequest request;

  @override
  List<Object?> get props => [incidentId, request];
}

/// Forget the last result: the dialog opens clean.
final class RecordStepResetEvent extends RecordStepEvent {
  const RecordStepResetEvent();
}
