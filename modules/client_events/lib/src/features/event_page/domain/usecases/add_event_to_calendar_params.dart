import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:equatable/equatable.dart';

class AddEventToCalendarParams extends Equatable {
  const AddEventToCalendarParams({
    required this.event,
    required this.languageCode,
  });

  final EventPageDetail event;

  /// The interface language, for the event link.
  final String languageCode;

  @override
  List<Object?> get props => [event, languageCode];
}
