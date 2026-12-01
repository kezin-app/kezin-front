part of 'kz_user_count_summary_bloc.dart';

sealed class KzUserCountSummaryEvent extends Equatable {
  const KzUserCountSummaryEvent();

  @override
  List<Object?> get props => const [];
}

final class KzUserCountSummaryStartedEvent extends KzUserCountSummaryEvent {
  const KzUserCountSummaryStartedEvent();
}

final class KzUserCountSummaryRefreshedEvent extends KzUserCountSummaryEvent {
  const KzUserCountSummaryRefreshedEvent();
}
