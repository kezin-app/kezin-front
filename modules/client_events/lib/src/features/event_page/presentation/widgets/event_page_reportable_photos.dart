import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_photos.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The photos of the event page: anyone but the event's own organizer can
/// report a photo from the viewer (BRQ-11 S5, R13, A6). No photos show
/// nothing and read no state.
class EventPageReportablePhotos extends StatelessWidget {
  const EventPageReportablePhotos({
    required this.photos,
    required this.title,
    super.key,
  });

  final List<EventImage> photos;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();
    final isOrganizer = context.select<ParticipationBloc, bool>(
      (bloc) => bloc.state.mine?.relation == ParticipationRelation.organizer,
    );
    return EventPagePhotos(
      photos: photos,
      title: title,
      reportable: !isOrganizer,
    );
  }
}
