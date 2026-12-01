part of 'staff_web_push_bloc.dart';

final class StaffWebPushState extends Equatable {
  const StaffWebPushState({
    this.status = WebPushStatus.unknown,
    this.busy = false,
    this.answers = 0,
  });

  final WebPushStatus status;

  /// The browser prompt or the registration is running.
  final bool busy;

  /// How many answers came; the shell asks the explanation again only for a
  /// fresh [WebPushStatus.needsPrompt] answer.
  final int answers;

  @override
  List<Object?> get props => [status, busy, answers];
}
