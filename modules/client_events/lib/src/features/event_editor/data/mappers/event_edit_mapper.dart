import 'package:client_events/src/features/event_editor/data/api/event_edit/kezin_event_edit_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/mappers/photos_alt_text.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';

/// The organizer view of an event as the form's [EventDraft] (BRQ-04 S2).
/// An unknown option value reads as unset.
extension EventEditViewMapper on api.EventEditView {
  EventEditSnapshot toSnapshot() {
    final place = location?.place;
    final address = location?.address;
    final meeting = meetingPoint;
    final restriction = this.restriction;
    return EventEditSnapshot(
      cityId: location?.city?.id,
      joinedCount: joinedCount ?? 0,
      draft: EventDraft(
        visibility: DraftVisibility.fromWire(type),
        title: title ?? '',
        description: description ?? '',
        categoryId: category?.id,
        startAt: DateTime.tryParse(startAt ?? '')?.toUtc(),
        endAt: DateTime.tryParse(endAt ?? '')?.toUtc(),
        location: address == null
            ? null
            : DraftLocation(
                address: address.text,
                placeId: place?.placeId,
                placeName: place?.name,
                latitude: address.point.lat.toDouble(),
                longitude: address.point.lng.toDouble(),
              ),
        meetingPoint: meeting == null
            ? null
            : DraftMeetingPoint(
                address: meeting.address.text,
                latitude: meeting.address.point.lat.toDouble(),
                longitude: meeting.address.point.lng.toDouble(),
                note: meeting.note ?? '',
              ),
        capacity: capacity,
        joinPolicy:
            DraftJoinPolicy.fromWire(joinPolicy) ?? DraftJoinPolicy.open,
        languages: {
          for (final language in languages ?? const <String>[])
            ?DraftLanguage.fromWire(language),
        },
        restriction: restriction == null
            ? null
            : DraftRestriction(
                ageMin: restriction.ageMin,
                ageMax: restriction.ageMax,
                gender: DraftGender.fromWire(restriction.gender),
                justification: DraftJustification.fromWire(
                  restriction.justification,
                ),
              ),
        skillLevel: DraftSkillLevel.fromWire(attributes?.skillLevel),
        equipment: attributes?.equipment ?? '',
        photos: [
          for (final photo in photos ?? const <api.Photo>[])
            if (photo.mediaId != null)
              DraftPhoto(mediaId: photo.mediaId ?? '', url: photo.url),
        ],
        photosAltText: sharedPhotosAltText([
          for (final photo in photos ?? const <api.Photo>[]) photo.altText,
        ]),
      ),
    );
  }
}

/// The `events_update_event` request of an edited Draft. A removed Meeting
/// Point, restriction or attribute set is sent as an explicit null.
extension EventUpdateRequestMapper on EventDraft {
  api.EventUpdateRequest toUpdateRequest({required String? cityId}) {
    final place = location;
    final meeting = meetingPoint;
    final restriction = this.restriction;
    // The edit contract takes the text as well (BRQ-04 S2.3: a changed title
    // or description is re-screened); the generated slice does not list it
    // and keeps unknown keys, so it travels with the explicit nulls.
    final cleared = <String, Object?>{
      'title': title.trim(),
      'description': description.trim(),
      if (meeting == null) 'meeting_point': null,
      if (restriction == null) 'restriction': null,
      if (skillLevel == null && equipment.trim().isEmpty) 'attributes': null,
    };
    return api.EventUpdateRequest(
      categoryId: categoryId,
      languages: [for (final language in languages) language.wire],
      startAt: startAt?.toUtc().toIso8601String(),
      endAt: endAt?.toUtc().toIso8601String(),
      cityId: cityId,
      location: place == null
          ? null
          : api.EventLocationInput(
              placeId: place.placeId,
              address: place.placeId != null || !place.hasPoint
                  ? null
                  : api.Address(
                      text: place.address,
                      point: api.GeoPoint(
                        lat: place.latitude ?? 0,
                        lng: place.longitude ?? 0,
                      ),
                    ),
            ),
      meetingPoint: meeting == null
          ? null
          : api.MeetingPointInput(
              address: api.Address(
                text: meeting.address,
                point: api.GeoPoint(
                  lat: meeting.latitude ?? 0,
                  lng: meeting.longitude ?? 0,
                ),
              ),
              note: meeting.note.trim().isEmpty ? null : meeting.note.trim(),
            ),
      capacity: capacity,
      joinPolicy: joinPolicy.wire,
      restriction: restriction == null
          ? null
          : api.RestrictionInput(
              ageMin: restriction.ageMin,
              ageMax: restriction.ageMax,
              gender: restriction.gender?.wire,
              justification: restriction.justification?.wire ?? '',
            ),
      attributes: skillLevel == null && equipment.trim().isEmpty
          ? null
          : api.AttributesInput(
              skillLevel: skillLevel?.wire,
              equipment: equipment.trim().isEmpty ? null : equipment.trim(),
            ),
      photos: [
        for (final photo in photos)
          api.PhotoInput(mediaId: photo.mediaId, altText: photoAltText),
      ],
      additionalProperties: cleared,
    );
  }
}
