import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_body.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The content of the Feed tab (BRQ-03 S1): owns its [FeedBloc] and opens
/// the event page of a card and the organizer's profile route through the
/// route contracts of `shared`, which the client app registers. A guest who
/// taps an organizer meets the registration wall and no profile request is
/// made (BRQ-03 AC10).
class FeedView extends StatelessWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<FeedBloc>()..add(const FeedEvent.started()),
      ),
      BlocProvider(
        create: (context) =>
            context.di<FeedModeBloc>()..add(const FeedModeEvent.started()),
      ),
    ],
    child: FeedBody(
      onOpenEvent: (eventId) =>
          context.openClientRoute(EventRouteContract(eventId)),
      onOpenOrganizer: (userId) =>
          context.openClientRoute(ProfileRouteContract(userId)),
    ),
  );
}
