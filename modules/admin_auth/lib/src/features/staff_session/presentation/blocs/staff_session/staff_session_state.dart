part of 'staff_session_bloc.dart';

final class StaffSessionState extends Equatable {
  const StaffSessionState({
    this.staff,
    this.status = const StateStatus.initial(),
    this.endReason,
    this.shellOwnerId,
  });

  /// The signed-in staff member, or null.
  final StaffMember? staff;

  final StateStatus status;

  /// Why the server ended the last session; shown on the sign-in screen
  /// until someone signs in.
  final StaffSessionEndReason? endReason;

  /// The `user_id` of the staff member whose session the server ended.
  /// Their shell stays in memory under the sign-in screen, so signing in
  /// again returns them to the same screen with unsaved input (NFR-08).
  final String? shellOwnerId;

  /// Whether an ended session keeps its shell under the sign-in screen.
  bool get keepsShell => staff == null && shellOwnerId != null;

  /// The staff member the shell belongs to (signed in, or ended).
  String? get shellUserId => staff?.userId ?? shellOwnerId;

  @override
  List<Object?> get props => [staff, status, endReason, shellOwnerId];
}
