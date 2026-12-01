part of 'kz_user_count_summary_bloc.dart';

final class KzUserCountSummaryState extends Equatable {
  const KzUserCountSummaryState({
    this.status = const StateStatus.initial(),
    this.summary,
    this.access = const AnalyticsAccess.full(),
  });

  final StateStatus status;

  /// The dashboard as the server worked it out; null before the first load.
  final KzUserCountSummary? summary;
  final AnalyticsAccess access;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  KzUserCountSummaryState copyWith({
    StateStatus? status,
    KzUserCountSummary? summary,
    AnalyticsAccess? access,
  }) => KzUserCountSummaryState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    access: access ?? this.access,
  );

  @override
  List<Object?> get props => [status, summary, access];
}
