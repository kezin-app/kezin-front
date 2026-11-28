import 'package:equatable/equatable.dart';

/// The staff member a queue item is assigned to.
final class ReportStaffRef extends Equatable {
  const ReportStaffRef({required this.userId, required this.displayName});

  final String userId;
  final String displayName;

  @override
  List<Object?> get props => [userId, displayName];
}
