import 'package:client_events/src/features/event_editor/data/api/event_publish/kezin_event_publish_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';

/// The `events_create_event` request of a Draft that passed the rules
/// (BRQ-04 §4.7). A catalog place is sent by its id only; an address needs
/// its map point. The Meeting Point is a text in the editor: it travels as
/// the address text of the contract's Meeting Point, at its own point when
/// it has one and at the point of the Event Location otherwise.
extension EventCreateRequestMapper on EventDraft {
  api.EventCreateRequest toCreateRequest({required String cityId}) {
    final place = location;
    final meeting = meetingPoint;
    final restriction = this.restriction;
    final cost = costOutside;
    return api.EventCreateRequest(
      clientDraftId: clientDraftId ?? '',
      type: visibility?.wire ?? '',
      title: title.trim(),
      description: description.trim(),
      categoryId: categoryId ?? '',
      languages: [for (final language in languages) language.wire],
      startAt: (startAt ?? DateTime.now()).toUtc().toIso8601String(),
      endAt: (endAt ?? DateTime.now()).toUtc().toIso8601String(),
      cityId: cityId,
      location: api.EventLocationInput(
        placeId: place?.placeId,
        address: place?.placeId == null && place != null
            ? _address(place.address, place.latitude, place.longitude)
            : null,
      ),
      meetingPoint: meeting == null
          ? null
          : api.EventMeetingPointInput(
              address: api.Address(
                text: meeting.address.trim(),
                point: api.GeoPoint(
                  lat: meeting.latitude ?? place?.latitude ?? 0,
                  lng: meeting.longitude ?? place?.longitude ?? 0,
                ),
              ),
              note: meeting.note.trim().isEmpty ? null : meeting.note.trim(),
            ),
      capacity: capacity ?? 0,
      joinPolicy: joinPolicy.wire,
      restriction: restriction == null
          ? null
          : api.EventRestrictionInput(
              ageMin: restriction.ageMin,
              ageMax: restriction.ageMax,
              gender: restriction.gender?.wire,
              justification: restriction.justification?.wire ?? '',
            ),
      attributes: skillLevel == null && equipment.trim().isEmpty && cost == null
          ? null
          : api.EventAttributesInput(
              skillLevel: skillLevel?.wire,
              equipment: equipment.trim().isEmpty ? null : equipment.trim(),
              costOutside: cost == null
                  ? null
                  : api.EventCostOutsideInput(
                      amountKzt: cost.amountKzt ?? 0,
                      covers: cost.covers.trim(),
                      howPaid: cost.howPaid.trim().isEmpty
                          ? null
                          : cost.howPaid.trim(),
                    ),
            ),
      photos: [
        for (final photo in photos)
          api.EventPhotoInput(mediaId: photo.mediaId, altText: photoAltText),
      ],
    );
  }

  static api.Address? _address(String text, double? lat, double? lng) =>
      lat == null || lng == null
      ? null
      : api.Address(
          text: text,
          point: api.GeoPoint(lat: lat, lng: lng),
        );
}
