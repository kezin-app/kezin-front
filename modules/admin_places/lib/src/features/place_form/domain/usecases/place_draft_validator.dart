import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';

/// The rules of the place form that the contract states, checked before any
/// request (BRQ-13 S6 step 1): names in the three languages, the Russian
/// text as the base of every curated text, a point, the weekly hours of a
/// venue and the access rules of a nature place. The server stays the
/// authority and refuses the same with `PLACE_KIND_FIELDS_INVALID`,
/// `PLACE_HOURS_INVALID` and `VALIDATION_ERROR`.
abstract final class PlaceDraftValidator {
  static final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _monthDay = RegExp(r'^(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$');

  static List<PlaceFormIssue> validate(PlaceDraft draft) {
    final issues = <PlaceFormIssue>[];

    void name(String value, PlaceFormField field) {
      final length = value.trim().length;
      if (length == 0) {
        issues.add(PlaceFormIssue(field, PlaceFormIssueKind.required));
      } else if (length > PlaceFormRules.nameMaxLength) {
        issues.add(PlaceFormIssue(field, PlaceFormIssueKind.tooLong));
      }
    }

    void text(PlaceText value, PlaceFormField field) {
      final kind = _textIssue(value);
      if (kind != null) issues.add(PlaceFormIssue(field, kind));
    }

    name(draft.nameRu, PlaceFormField.nameRu);
    name(draft.nameKk, PlaceFormField.nameKk);
    name(draft.nameEn, PlaceFormField.nameEn);
    text(draft.shortDescription, PlaceFormField.shortDescription);
    text(draft.description, PlaceFormField.description);
    text(draft.howToGet, PlaceFormField.howToGet);
    text(draft.tips, PlaceFormField.tips);

    final address = draft.address.trim().length;
    if (address < PlaceFormRules.addressMinLength) {
      issues.add(
        const PlaceFormIssue(
          PlaceFormField.address,
          PlaceFormIssueKind.required,
        ),
      );
    } else if (address > PlaceFormRules.addressMaxLength) {
      issues.add(
        const PlaceFormIssue(
          PlaceFormField.address,
          PlaceFormIssueKind.tooLong,
        ),
      );
    }

    final lat = draft.latitude;
    final lng = draft.longitude;
    if (lat == null || lng == null) {
      issues.add(
        const PlaceFormIssue(PlaceFormField.point, PlaceFormIssueKind.required),
      );
    } else if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      issues.add(
        const PlaceFormIssue(PlaceFormField.point, PlaceFormIssueKind.invalid),
      );
    }

    if (draft.kind == PlaceKind.venue) {
      final hours = draft.hours;
      if (hours == null || !hours.hasAnyInterval) {
        issues.add(
          const PlaceFormIssue(
            PlaceFormField.openingHours,
            PlaceFormIssueKind.required,
          ),
        );
      } else if (hours.days.values.any(_invalidIntervals)) {
        issues.add(
          const PlaceFormIssue(
            PlaceFormField.openingHours,
            PlaceFormIssueKind.invalid,
          ),
        );
      }
      final dates = <String>{};
      for (final exception in draft.hoursExceptions) {
        final valid =
            _date.hasMatch(exception.date) &&
            DateTime.tryParse(exception.date) != null &&
            dates.add(exception.date) &&
            (exception.isClosed || exception.intervals.isNotEmpty) &&
            !_invalidIntervals(exception.intervals);
        if (!valid) {
          issues.add(
            const PlaceFormIssue(
              PlaceFormField.hoursException,
              PlaceFormIssueKind.invalid,
            ),
          );
          break;
        }
      }
      for (final exception in draft.hoursExceptions) {
        text(exception.note, PlaceFormField.hoursException);
      }
    } else {
      final access = draft.access;
      if (access != null) {
        text(access.seasonText, PlaceFormField.season);
        text(access.entryText, PlaceFormField.entryText);
        final start = access.seasonStart;
        final end = access.seasonEnd;
        if ((start == null) != (end == null) ||
            (start != null && !_monthDay.hasMatch(start)) ||
            (end != null && !_monthDay.hasMatch(end))) {
          issues.add(
            const PlaceFormIssue(
              PlaceFormField.season,
              PlaceFormIssueKind.invalid,
            ),
          );
        }
      }
    }

    if (draft.photos.length > PlaceFormRules.maxPhotos) {
      issues.add(
        const PlaceFormIssue(PlaceFormField.photos, PlaceFormIssueKind.invalid),
      );
    }
    for (var i = 0; i < draft.photos.length; i++) {
      final alt = draft.photos[i].altText.trimmed;
      final texts = [alt.ru, alt.kk, alt.en];
      final PlaceFormIssueKind? kind;
      if (texts.any((text) => text.isEmpty)) {
        kind = PlaceFormIssueKind.required;
      } else if (texts.any(
        (text) => text.length > PlaceFormRules.altTextMaxLength,
      )) {
        kind = PlaceFormIssueKind.tooLong;
      } else {
        kind = null;
      }
      if (kind != null) {
        issues.add(
          PlaceFormIssue(PlaceFormField.photoAltText, kind, photoIndex: i),
        );
      }
    }
    return issues;
  }

  static bool _invalidIntervals(List<PlaceInterval> intervals) =>
      intervals.any((interval) => !interval.isValid);

  static PlaceFormIssueKind? _textIssue(PlaceText value) {
    final text = value.trimmed;
    if (text.isEmpty) return null;
    if (text.ru.isEmpty) return PlaceFormIssueKind.russianMissing;
    if (text.ru.length > PlaceFormRules.textMaxLength ||
        text.kk.length > PlaceFormRules.textMaxLength ||
        text.en.length > PlaceFormRules.textMaxLength) {
      return PlaceFormIssueKind.tooLong;
    }
    return null;
  }
}
