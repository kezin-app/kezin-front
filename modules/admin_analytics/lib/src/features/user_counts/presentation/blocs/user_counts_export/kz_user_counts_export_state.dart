part of 'kz_user_counts_export_bloc.dart';

final class KzUserCountsExportState extends Equatable {
  const KzUserCountsExportState({this.status = const StateStatus.initial()});

  final StateStatus status;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status];
}
