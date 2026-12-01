import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

/// The three fields of a text in Russian, Kazakh and English.
class PlaceTextControllers {
  PlaceTextControllers([PlaceText initial = PlaceText.empty])
    : ru = TextEditingController(text: initial.ru),
      kk = TextEditingController(text: initial.kk),
      en = TextEditingController(text: initial.en);

  final TextEditingController ru;
  final TextEditingController kk;
  final TextEditingController en;

  PlaceText get value => PlaceText(ru: ru.text, kk: kk.text, en: en.text);

  void dispose() {
    ru.dispose();
    kk.dispose();
    en.dispose();
  }
}

/// One opening interval being edited: a time may be missing until it is
/// picked.
class PlaceIntervalEdit {
  const PlaceIntervalEdit({this.opens, this.closes});

  PlaceIntervalEdit.fromInterval(PlaceInterval interval)
    : opens = _parse(interval.opens),
      closes = _parse(interval.closes);

  final TimeOfDay? opens;
  final TimeOfDay? closes;

  PlaceIntervalEdit copyWith({TimeOfDay? opens, TimeOfDay? closes}) =>
      PlaceIntervalEdit(
        opens: opens ?? this.opens,
        closes: closes ?? this.closes,
      );

  PlaceInterval toInterval() =>
      PlaceInterval(opens: _format(opens), closes: _format(closes));

  static String _format(TimeOfDay? time) => time == null
      ? ''
      : '${time.hour.toString().padLeft(2, '0')}:'
            '${time.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? _parse(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

/// One date with other hours being edited.
class PlaceExceptionEdit {
  PlaceExceptionEdit({
    this.date,
    this.isClosed = true,
    this.intervals = const [],
    PlaceText note = PlaceText.empty,
  }) : note = PlaceTextControllers(note);

  DateTime? date;
  bool isClosed;
  List<PlaceIntervalEdit> intervals;
  final PlaceTextControllers note;

  PlaceHoursException toException() => PlaceHoursException(
    date: _isoDate(date),
    isClosed: isClosed,
    intervals: [for (final interval in intervals) interval.toInterval()],
    note: note.value,
  );

  void dispose() => note.dispose();

  static String _isoDate(DateTime? value) => value == null
      ? ''
      : '${value.year.toString().padLeft(4, '0')}-'
            '${value.month.toString().padLeft(2, '0')}-'
            '${value.day.toString().padLeft(2, '0')}';
}

/// One photo of the place being edited: the uploaded media and the alt text
/// in three languages.
class PlacePhotoEdit {
  PlacePhotoEdit(PlacePhoto photo)
    : mediaId = photo.mediaId,
      imageUrl = photo.imageUrl,
      altText = PlaceTextControllers(photo.altText);

  final String mediaId;
  final String? imageUrl;
  final PlaceTextControllers altText;

  PlacePhoto toPhoto() =>
      PlacePhoto(mediaId: mediaId, imageUrl: imageUrl, altText: altText.value);

  void dispose() => altText.dispose();
}

/// What the place form edits: the text controllers and the other values, kept
/// in one object so the form keeps what was typed while the screen rebuilds,
/// for example when the session ends and the staff member signs in again
/// (NFR-08). It builds the [PlaceDraft] the use case validates and sends; it
/// holds no rule.
class PlaceFormController extends ChangeNotifier {
  PlaceFormController({required this.catalog, PlaceDraft? initial})
    : kind = initial?.kind ?? PlaceKind.nature,
      subtype = initial?.subtype ?? PlaceKind.nature.subtypes.first,
      cityId = initial?.cityId ?? catalog.cities.firstOrNull?.id,
      districtId = initial?.districtId,
      names = PlaceTextControllers(
        PlaceText(
          ru: initial?.nameRu ?? '',
          kk: initial?.nameKk ?? '',
          en: initial?.nameEn ?? '',
        ),
      ),
      shortDescription = PlaceTextControllers(
        initial?.shortDescription ?? PlaceText.empty,
      ),
      description = PlaceTextControllers(
        initial?.description ?? PlaceText.empty,
      ),
      howToGet = PlaceTextControllers(initial?.howToGet ?? PlaceText.empty),
      tips = PlaceTextControllers(initial?.tips ?? PlaceText.empty),
      address = TextEditingController(text: initial?.address),
      seasonText = PlaceTextControllers(
        initial?.access?.seasonText ?? PlaceText.empty,
      ),
      entryText = PlaceTextControllers(
        initial?.access?.entryText ?? PlaceText.empty,
      ),
      latitude = initial?.latitude,
      longitude = initial?.longitude,
      seasonStart = initial?.access?.seasonStart,
      seasonEnd = initial?.access?.seasonEnd,
      passRequired = initial?.access?.passRequired ?? false,
      categoryIds = [...?initial?.categoryIds],
      photos = [
        for (final photo in initial?.photos ?? const <PlacePhoto>[])
          PlacePhotoEdit(photo),
      ],
      days = {
        for (final day in PlaceWeekday.values)
          day: [
            for (final interval
                in initial?.hours?.of(day) ?? const <PlaceInterval>[])
              PlaceIntervalEdit.fromInterval(interval),
          ],
      },
      exceptions = [
        for (final exception
            in initial?.hoursExceptions ?? const <PlaceHoursException>[])
          PlaceExceptionEdit(
            date: DateTime.tryParse(exception.date),
            isClosed: exception.isClosed,
            intervals: [
              for (final interval in exception.intervals)
                PlaceIntervalEdit.fromInterval(interval),
            ],
            note: exception.note,
          ),
      ] {
    if (initial != null && !kind.subtypes.contains(subtype)) {
      subtype = kind.subtypes.first;
    }
  }

  final PlaceCatalog catalog;

  PlaceKind kind;
  PlaceSubtype subtype;
  String? cityId;
  String? districtId;

  /// The name in Russian, Kazakh and English.
  final PlaceTextControllers names;
  final PlaceTextControllers shortDescription;
  final PlaceTextControllers description;
  final PlaceTextControllers howToGet;
  final PlaceTextControllers tips;
  final TextEditingController address;
  double? latitude;
  double? longitude;
  final Map<PlaceWeekday, List<PlaceIntervalEdit>> days;
  final List<PlaceExceptionEdit> exceptions;
  final PlaceTextControllers seasonText;
  final PlaceTextControllers entryText;
  String? seasonStart;
  String? seasonEnd;
  bool passRequired;
  final List<String> categoryIds;

  /// The photos in order; the first is the cover (D-13).
  final List<PlacePhotoEdit> photos;

  void addPhoto(PlacePhoto photo) {
    photos.add(PlacePhotoEdit(photo));
    notifyListeners();
  }

  void removePhoto(int index) {
    photos.removeAt(index).dispose();
    notifyListeners();
  }

  /// Moves the photo at [from] to [to] (a position in the list as it is after
  /// the move); the photo at 0 is the cover.
  void movePhoto(int from, int to) {
    if (from == to || from < 0 || from >= photos.length) return;
    final target = to.clamp(0, photos.length - 1);
    photos.insert(target, photos.removeAt(from));
    notifyListeners();
  }

  /// A change of the kind keeps the subtype when it fits and picks the first
  /// one of the new kind otherwise.
  void setKind(PlaceKind value) {
    kind = value;
    if (!value.subtypes.contains(subtype)) subtype = value.subtypes.first;
    notifyListeners();
  }

  void setSubtype(PlaceSubtype value) {
    subtype = value;
    notifyListeners();
  }

  void setDistrict(String? value) {
    districtId = value;
    notifyListeners();
  }

  void setPoint({required double lat, required double lng, String? text}) {
    latitude = lat;
    longitude = lng;
    if (text != null) address.text = text;
    notifyListeners();
  }

  void setCategories(List<String> ids) {
    categoryIds
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  void setDay(PlaceWeekday day, List<PlaceIntervalEdit> intervals) {
    days[day] = intervals;
    notifyListeners();
  }

  void addException() {
    exceptions.add(PlaceExceptionEdit());
    notifyListeners();
  }

  void removeException(PlaceExceptionEdit exception) {
    exceptions.remove(exception);
    exception.dispose();
    notifyListeners();
  }

  void changed() => notifyListeners();

  void setSeason({String? start, String? end}) {
    seasonStart = start;
    seasonEnd = end;
    notifyListeners();
  }

  void setPassRequired({required bool value}) {
    passRequired = value;
    notifyListeners();
  }

  /// What the form holds, for the use case to validate and send.
  PlaceDraft toDraft() => PlaceDraft(
    cityId: cityId ?? '',
    districtId: districtId,
    kind: kind,
    subtype: subtype,
    nameRu: names.ru.text,
    nameKk: names.kk.text,
    nameEn: names.en.text,
    shortDescription: shortDescription.value,
    description: description.value,
    address: address.text,
    latitude: latitude,
    longitude: longitude,
    hours: kind == PlaceKind.venue
        ? PlaceHours(
            days: {
              for (final entry in days.entries)
                entry.key: [
                  for (final interval in entry.value) interval.toInterval(),
                ],
            },
          )
        : null,
    hoursExceptions: kind == PlaceKind.venue
        ? [for (final exception in exceptions) exception.toException()]
        : const [],
    access: kind == PlaceKind.nature
        ? PlaceAccess(
            seasonText: seasonText.value,
            seasonStart: seasonStart,
            seasonEnd: seasonEnd,
            entryText: entryText.value,
            passRequired: passRequired,
          )
        : null,
    howToGet: howToGet.value,
    tips: tips.value,
    photos: [for (final photo in photos) photo.toPhoto()],
    categoryIds: List.unmodifiable(categoryIds),
  );

  @override
  void dispose() {
    address.dispose();
    for (final trio in [
      names,
      shortDescription,
      description,
      howToGet,
      tips,
      seasonText,
      entryText,
    ]) {
      trio.dispose();
    }
    for (final exception in exceptions) {
      exception.dispose();
    }
    for (final photo in photos) {
      photo.dispose();
    }
    super.dispose();
  }
}
