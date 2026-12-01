import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_links.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_view.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The page of an event (BRQ-01 AC2, AC14, A20; BRQ-03 A8; BRQ-14 S3),
/// opened by the `EventRouteContract` for guests and users alike.
@RoutePage()
class EventPageScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventPageScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<EventPageBloc>(param1: eventId)
          ..add(const EventPageEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: KezinAppBar(
      title: context.l10n.eventPageTitle,
      onBack: () => unawaited(context.router.maybePop()),
    ),
    body: EventPageView(
      onBack: () => unawaited(context.router.maybePop()),
      onRoute: (point) => unawaited(openRoute(point)),
      onAttributionTap: () => unawaited(openMapAttribution()),
    ),
  );
}
