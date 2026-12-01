import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_draft_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/place_form_fixtures.dart';

Set<PlaceFormField> _fields(List<PlaceFormIssue> issues) => {
  for (final issue in issues) issue.field,
};

PlaceFormIssueKind? _kind(List<PlaceFormIssue> issues, PlaceFormField field) {
  for (final issue in issues) {
    if (issue.field == field) return issue.kind;
  }
  return null;
}

void main() {
  test('a complete nature place and a complete venue pass', () {
    expect(PlaceDraftValidator.validate(natureDraft()), isEmpty);
    expect(PlaceDraftValidator.validate(venueDraft()), isEmpty);
  });

  test('the name is required in all three languages', () {
    final issues = PlaceDraftValidator.validate(
      natureDraft(nameRu: ' ', nameKk: '', nameEn: 'x' * 121),
    );
    expect(_kind(issues, PlaceFormField.nameRu), PlaceFormIssueKind.required);
    expect(_kind(issues, PlaceFormField.nameKk), PlaceFormIssueKind.required);
    expect(_kind(issues, PlaceFormField.nameEn), PlaceFormIssueKind.tooLong);
  });

  test('Kazakh or English without Russian is refused, none at all is fine', () {
    expect(
      _kind(
        PlaceDraftValidator.validate(
          natureDraft(howToGet: const PlaceText(kk: 'Жол')),
        ),
        PlaceFormField.howToGet,
      ),
      PlaceFormIssueKind.russianMissing,
    );
    expect(
      PlaceDraftValidator.validate(
        natureDraft(howToGet: const PlaceText(ru: 'Автобус 12')),
      ),
      isEmpty,
    );
    expect(
      _kind(
        PlaceDraftValidator.validate(
          natureDraft(howToGet: PlaceText(ru: 'x' * 2001)),
        ),
        PlaceFormField.howToGet,
      ),
      PlaceFormIssueKind.tooLong,
    );
  });

  test('the address and the point are required', () {
    final issues = PlaceDraftValidator.validate(
      natureDraft(address: 'ab', latitude: null, longitude: null),
    );
    expect(_fields(issues), {PlaceFormField.address, PlaceFormField.point});
    expect(
      _kind(
        PlaceDraftValidator.validate(natureDraft(latitude: 91, longitude: 0)),
        PlaceFormField.point,
      ),
      PlaceFormIssueKind.invalid,
    );
  });

  group('a venue', () {
    test('needs weekly hours with at least one interval', () {
      expect(
        _kind(
          PlaceDraftValidator.validate(venueDraft(hours: null)),
          PlaceFormField.openingHours,
        ),
        PlaceFormIssueKind.required,
      );
      expect(
        _kind(
          PlaceDraftValidator.validate(venueDraft(hours: PlaceHours.empty)),
          PlaceFormField.openingHours,
        ),
        PlaceFormIssueKind.required,
      );
    });

    test('refuses an interval that opens and closes at the same time', () {
      final issues = PlaceDraftValidator.validate(
        venueDraft(
          hours: const PlaceHours(
            days: {
              PlaceWeekday.monday: [
                PlaceInterval(opens: '10:00', closes: '10:00'),
              ],
            },
          ),
        ),
      );
      expect(
        _kind(issues, PlaceFormField.openingHours),
        PlaceFormIssueKind.invalid,
      );
    });

    test('accepts a closing time after midnight', () {
      final issues = PlaceDraftValidator.validate(
        venueDraft(
          hours: const PlaceHours(
            days: {
              PlaceWeekday.friday: [
                PlaceInterval(opens: '18:00', closes: '02:00'),
              ],
            },
          ),
        ),
      );
      expect(issues, isEmpty);
    });

    test('an interval with a time still to pick is refused', () {
      final issues = PlaceDraftValidator.validate(
        venueDraft(
          hours: const PlaceHours(
            days: {
              PlaceWeekday.monday: [PlaceInterval(opens: '10:00', closes: '')],
            },
          ),
        ),
      );
      expect(
        _kind(issues, PlaceFormField.openingHours),
        PlaceFormIssueKind.invalid,
      );
    });

    test('exceptions need a date, once, and intervals unless closed', () {
      PlaceFormIssueKind? check(List<PlaceHoursException> exceptions) => _kind(
        PlaceDraftValidator.validate(venueDraft(exceptions: exceptions)),
        PlaceFormField.hoursException,
      );
      expect(check(const [PlaceHoursException(date: '2026-12-31')]), isNull);
      expect(
        check(const [PlaceHoursException(date: '')]),
        PlaceFormIssueKind.invalid,
      );
      expect(
        check(const [
          PlaceHoursException(date: '2026-12-31'),
          PlaceHoursException(date: '2026-12-31'),
        ]),
        PlaceFormIssueKind.invalid,
      );
      expect(
        check(const [PlaceHoursException(date: '2026-12-31', isClosed: false)]),
        PlaceFormIssueKind.invalid,
      );
      expect(
        check(const [
          PlaceHoursException(
            date: '2026-12-31',
            isClosed: false,
            intervals: [PlaceInterval(opens: '12:00', closes: '16:00')],
          ),
        ]),
        isNull,
      );
    });
  });

  group('a nature place', () {
    test('needs both season dates or neither', () {
      PlaceFormIssueKind? season(PlaceAccess access) => _kind(
        PlaceDraftValidator.validate(natureDraft(access: access)),
        PlaceFormField.season,
      );
      expect(season(PlaceAccess.empty), isNull);
      expect(
        season(const PlaceAccess(seasonStart: '05-01', seasonEnd: '09-30')),
        isNull,
      );
      expect(
        season(const PlaceAccess(seasonStart: '05-01')),
        PlaceFormIssueKind.invalid,
      );
      expect(
        season(const PlaceAccess(seasonStart: '13-01', seasonEnd: '09-30')),
        PlaceFormIssueKind.invalid,
      );
    });

    test('the season and entry texts follow the Russian-first rule', () {
      final issues = PlaceDraftValidator.validate(
        natureDraft(
          access: const PlaceAccess(
            seasonText: PlaceText(en: 'Summer'),
            entryText: PlaceText(kk: 'Кіру'),
          ),
        ),
      );
      expect(_fields(issues), {
        PlaceFormField.season,
        PlaceFormField.entryText,
      });
    });
  });

  group('photos', () {
    PlacePhoto photo(
      int i, {
      String ru = 'a',
      String kk = 'b',
      String en = 'c',
    }) => PlacePhoto(
      mediaId: 'media-$i',
      altText: PlaceText(ru: ru, kk: kk, en: en),
    );

    test('with alt text in the three languages they pass', () {
      expect(
        PlaceDraftValidator.validate(
          natureDraft(photos: [photo(1), photo(2)]),
        ),
        isEmpty,
      );
    });

    test('alt text missing in any language is refused for that photo', () {
      final issues = PlaceDraftValidator.validate(
        natureDraft(
          photos: [
            photo(1),
            photo(2, kk: ' '),
            photo(3, en: ''),
          ],
        ),
      );
      expect(
        issues,
        const [
          PlaceFormIssue(
            PlaceFormField.photoAltText,
            PlaceFormIssueKind.required,
            photoIndex: 1,
          ),
          PlaceFormIssue(
            PlaceFormField.photoAltText,
            PlaceFormIssueKind.required,
            photoIndex: 2,
          ),
        ],
      );
    });

    test('alt text over 120 characters is too long', () {
      final issues = PlaceDraftValidator.validate(
        natureDraft(photos: [photo(1, ru: 'x' * 121)]),
      );
      expect(
        _kind(issues, PlaceFormField.photoAltText),
        PlaceFormIssueKind.tooLong,
      );
    });

    test('an 11th photo is refused', () {
      final issues = PlaceDraftValidator.validate(
        natureDraft(photos: [for (var i = 0; i < 11; i++) photo(i)]),
      );
      expect(_kind(issues, PlaceFormField.photos), PlaceFormIssueKind.invalid);
      expect(
        PlaceDraftValidator.validate(
          natureDraft(photos: [for (var i = 0; i < 10; i++) photo(i)]),
        ),
        isEmpty,
      );
    });
  });
}
