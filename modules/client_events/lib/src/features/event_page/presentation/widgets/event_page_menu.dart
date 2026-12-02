import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "More" action of the event page app bar with "Report" (BRQ-11 S1,
/// A6). It opens the report through the `ReportRouteContract`; the event's
/// own organizer is not offered it, and it shows once the page loaded.
class EventPageMenu extends StatelessWidget {
  const EventPageMenu({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final event = context.select<EventPageBloc, String?>(
      (bloc) => bloc.state.event?.title,
    );
    final isOrganizer = context.select<ParticipationBloc, bool>(
      (bloc) => bloc.state.mine?.relation == ParticipationRelation.organizer,
    );
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    final contract = ReportRouteContract(
      kind: ReportTargetKind.event,
      targetId: eventId,
      subject: event,
    );
    if (event == null || isOrganizer || !registry.canOpen(contract)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Builder(
      builder: (anchor) => KezinIconButton(
        icon: KezinIcons.moreVert,
        semanticLabel: l10n.eventPageMenu,
        type: KezinButtonType.text,
        onPressed: () => KezinMenu.show(
          anchor,
          items: [
            KezinMenuItem(
              label: l10n.eventPageReport,
              onSelected: () => registry.open(contract),
            ),
          ],
        ),
      ),
    );
  }
}
