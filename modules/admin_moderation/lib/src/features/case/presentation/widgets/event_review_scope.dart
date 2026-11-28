import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Provides the [EventReviewBloc] of an `event_review` case to [builder]:
/// it loads the review of the event once and again whenever the case is
/// reloaded or replaced (a decision, a conflict, "Refresh"), so the page
/// always shows the review the server has now. Only a case of this kind is
/// wrapped, so no other case screen needs the bloc (BRQ-04 S4; BRQ-13 R3).
class EventReviewScope extends StatelessWidget {
  const EventReviewScope({
    required this.eventId,
    required this.builder,
    super.key,
  });

  final String eventId;
  final Widget Function(BuildContext context, EventReviewState state) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<EventReviewBloc>()..add(EventReviewStartedEvent(eventId)),
    child: BlocListener<CaseBloc, CaseState>(
      listenWhen: (previous, current) =>
          (previous.status.isLoading && current.status is SuccessStateStatus) ||
          previous.loadedAt != current.loadedAt ||
          previous.opened?.detail != current.opened?.detail,
      listener: (context, state) => context.read<EventReviewBloc>().add(
        const EventReviewRefreshedEvent(),
      ),
      child: BlocBuilder<EventReviewBloc, EventReviewState>(builder: builder),
    ),
  );
}
