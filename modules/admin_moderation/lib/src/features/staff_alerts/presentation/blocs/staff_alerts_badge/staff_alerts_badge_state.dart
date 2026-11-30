part of 'staff_alerts_badge_bloc.dart';

final class StaffAlertsBadgeState extends Equatable {
  const StaffAlertsBadgeState({this.count, this.answers = 0});

  /// The unread count; null until the first answer.
  final int? count;

  /// How many answers came; every answer is a new state, so the badge is
  /// set again even when the count is the one before (the alerts list may
  /// have set another count meanwhile).
  final int answers;

  @override
  List<Object?> get props => [count, answers];
}
