import 'package:client_events/src/features/event_editor/data/mappers/photos_alt_text.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';

/// The device JSON of a Draft (D7). Reading is forgiving: an unknown option
/// value reads as unset, a wrong type throws and the store treats the whole
/// value as unreadable.
extension EventDraftJson on EventDraft {
  Map<String, Object?> toJson() => {
    'client_draft_id': clientDraftId,
    'visibility': visibility?.wire,
    'title': title,
    'description': description,
    'category_id': categoryId,
    'start_at': startAt?.toUtc().toIso8601String(),
    'end_at': endAt?.toUtc().toIso8601String(),
    'location': switch (location) {
      final location? => {
        'address': location.address,
        'place_id': location.placeId,
        'place_name': location.placeName,
        'lat': location.latitude,
        'lng': location.longitude,
      },
      null => null,
    },
    'meeting_point': switch (meetingPoint) {
      final point? => {
        'address': point.address,
        'lat': point.latitude,
        'lng': point.longitude,
        'note': point.note,
      },
      null => null,
    },
    'capacity': capacity,
    'join_policy': joinPolicy.wire,
    'join_policy_adjusted': joinPolicyAdjusted,
    'languages': [for (final language in languages) language.wire],
    'restriction': switch (restriction) {
      final restriction? => {
        'age_min': restriction.ageMin,
        'age_max': restriction.ageMax,
        'gender': restriction.gender?.wire,
        'justification': restriction.justification?.wire,
      },
      null => null,
    },
    'skill_level': skillLevel?.wire,
    'equipment': equipment,
    'cost_outside': switch (costOutside) {
      final cost? => {
        'amount_kzt': cost.amountKzt,
        'covers': cost.covers,
        'how_paid': cost.howPaid,
      },
      null => null,
    },
    'photos': [
      for (final photo in photos)
        {
          'media_id': photo.mediaId,
          'url': photo.url,
          'filename': photo.filename,
          'size_bytes': photo.sizeBytes,
        },
    ],
    'photos_alt_text': photosAltText,
    'saved_at': savedAt?.toUtc().toIso8601String(),
  };

  static EventDraft fromJson(Map<String, Object?> json) {
    DateTime? time(String key) {
      final value = json[key];
      return value is String ? DateTime.parse(value).toUtc() : null;
    }

    final restriction = json['restriction'];
    final cost = json['cost_outside'];
    final location = json['location'];
    final meetingPoint = json['meeting_point'];
    return EventDraft(
      clientDraftId: json['client_draft_id'] as String?,
      visibility: DraftVisibility.fromWire(json['visibility']),
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      categoryId: json['category_id'] as String?,
      startAt: time('start_at'),
      endAt: time('end_at'),
      location: location is Map<String, Object?>
          ? DraftLocation(
              address: (location['address'] as String?) ?? '',
              placeId: location['place_id'] as String?,
              placeName: location['place_name'] as String?,
              latitude: (location['lat'] as num?)?.toDouble(),
              longitude: (location['lng'] as num?)?.toDouble(),
            )
          : null,
      meetingPoint: meetingPoint is Map<String, Object?>
          ? DraftMeetingPoint(
              address: (meetingPoint['address'] as String?) ?? '',
              latitude: (meetingPoint['lat'] as num?)?.toDouble(),
              longitude: (meetingPoint['lng'] as num?)?.toDouble(),
              note: (meetingPoint['note'] as String?) ?? '',
            )
          : null,
      capacity: json['capacity'] as int?,
      joinPolicy:
          DraftJoinPolicy.fromWire(json['join_policy']) ?? DraftJoinPolicy.open,
      joinPolicyAdjusted: (json['join_policy_adjusted'] as bool?) ?? false,
      languages: {
        for (final value in (json['languages'] as List<Object?>? ?? const []))
          ?DraftLanguage.fromWire(value),
      },
      restriction: restriction is Map<String, Object?>
          ? DraftRestriction(
              ageMin: restriction['age_min'] as int?,
              ageMax: restriction['age_max'] as int?,
              gender: DraftGender.fromWire(restriction['gender']),
              justification: DraftJustification.fromWire(
                restriction['justification'],
              ),
            )
          : null,
      skillLevel: DraftSkillLevel.fromWire(json['skill_level']),
      equipment: (json['equipment'] as String?) ?? '',
      // A Draft kept by an earlier version has no cost and no save time.
      costOutside: cost is Map<String, Object?>
          ? DraftCostOutside(
              amountKzt: cost['amount_kzt'] as int?,
              covers: (cost['covers'] as String?) ?? '',
              howPaid: (cost['how_paid'] as String?) ?? '',
            )
          : null,
      savedAt: time('saved_at'),
      photos: [
        for (final photo in (json['photos'] as List<Object?>? ?? const []))
          if (photo is Map<String, Object?>) ?_photo(photo),
      ],
      // A Draft kept before the shared description holds one per photo.
      photosAltText:
          (json['photos_alt_text'] as String?) ??
          sharedPhotosAltText([
            for (final photo in (json['photos'] as List<Object?>? ?? const []))
              if (photo is Map<String, Object?>) photo['alt_text'] as String?,
          ]),
    );
  }
}

DraftPhoto? _photo(Map<String, Object?> json) {
  final mediaId = json['media_id'];
  final url = json['url'];
  if (mediaId is! String || url is! String) return null;
  return DraftPhoto(
    mediaId: mediaId,
    url: url,
    filename: json['filename'] as String?,
    sizeBytes: json['size_bytes'] as int?,
  );
}
