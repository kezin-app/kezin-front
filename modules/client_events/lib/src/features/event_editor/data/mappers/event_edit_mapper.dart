import 'package:client_events/src/features/event_editor/data/api/event_edit/kezin_event_edit_api.dart'
    as api;
import 'package:client_events/src/features/event_editor/data/mappers/photos_alt_text.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_edit_snapshot.dart';

/// The organizer view of an event as the editor's [EventDraft] (BRQ-04 S2).
/// An unknown option value reads as unset.
extension EventEditViewMapper on api.EventEditView {
  EventEditSnapshot toSnapshot() {
    final place = location?.place;
    final address = location?.address;
    final meeting = meetingPoint;
    final restriction = this.restriction;
    final cost = attributes?.costOutside;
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
        costOutside: cost == null
            ? null
            : DraftCostOutside(
                amountKzt: cost.amountKzt,
                covers: cost.covers,
                howPaid: cost.howPaid ?? '',
              ),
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

/// The `events_update_event` request of an edited Draft. The text (a changed
/// title or description is screened again, BRQ-04 S2.3), the Meeting Point,
/// the restriction and the attributes travel as extra keys of the generated
/// request: the last three must be an explicit null when they were removed,
/// which a generated field cannot say. The Meeting Point is a text in the
/// editor: it goes as the address text, at its own point when it has one and
/// at the point of the Event Location otherwise.
extension EventUpdateRequestMapper on EventDraft {
  api.EventUpdateRequest toUpdateRequest({required String? cityId}) {
    final place = location;
    final meeting = meetingPoint;
    final restriction = this.restriction;
    final cost = costOutside;
    final noAttributes =
        skillLevel == null && equipment.trim().isEmpty && cost == null;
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
      capacity: capacity,
      joinPolicy: joinPolicy.wire,
      photos: [
        for (final photo in photos)
          api.PhotoInput(mediaId: photo.mediaId, altText: photoAltText),
      ],
      additionalProperties: {
        'title': title.trim(),
        'description': description.trim(),
        'meeting_point': meeting == null
            ? null
            : {
                'address': {
                  'text': meeting.address.trim(),
                  'point': {
                    'lat': meeting.latitude ?? place?.latitude ?? 0,
                    'lng': meeting.longitude ?? place?.longitude ?? 0,
                  },
                },
                'note': meeting.note.trim().isEmpty
                    ? null
                    : meeting.note.trim(),
              },
        'restriction': restriction == null
            ? null
            : {
                'age_min': restriction.ageMin,
                'age_max': restriction.ageMax,
                'gender': restriction.gender?.wire,
                'justification': restriction.justification?.wire ?? '',
              },
        'attributes': noAttributes
            ? null
            : {
                'skill_level': ?skillLevel?.wire,
                if (equipment.trim().isNotEmpty) 'equipment': equipment.trim(),
                if (cost != null)
                  'cost_outside': {
                    'amount_kzt': cost.amountKzt ?? 0,
                    'covers': cost.covers.trim(),
                    'how_paid': cost.howPaid.trim().isEmpty
                        ? null
                        : cost.howPaid.trim(),
                  },
              },
      },
    );
  }
}
