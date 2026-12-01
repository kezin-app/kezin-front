import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Place details (BRQ-04 S7.3): photos, description, the hours of the event
/// date and the whole week or the access rules, how to get there and tips,
/// then «Выбрать это место».
class PlaceDetailView extends StatelessWidget {
  const PlaceDetailView({
    required this.place,
    required this.onChoose,
    super.key,
  });

  final PlaceDetails place;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final emphasized = context.kezinTextEmphasized;
    final summary = place.summary;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final photos = place.photos.isEmpty
        ? [
            if (summary.coverUrl != null)
              PlacePhoto(
                url: summary.coverUrl ?? '',
                altText: summary.coverAlt,
              ),
          ]
        : place.photos;
    final checked = placeCheckedText(context, summary);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  for (final photo in photos)
                    KezinImage(
                      ratio: KezinImageRatio.sixteenNine,
                      image: placeImage(
                        context,
                        photo.url,
                        logicalWidth: 600,
                      ),
                      alt: photo.altText ?? summary.name,
                    ),
                  Text(summary.name, style: emphasized.headlineSmall),
                  Text(
                    [
                      summary.kindLabel,
                      summary.district,
                    ].whereType<String>().join(' · '),
                    style: text.bodyMedium,
                  ),
                  Text(summary.addressText, style: text.bodyMedium),
                  if (summary.isClosedForEvent)
                    KezinCallout(
                      title: l10n.eventPlaceClosedAtTime,
                      description: placeHoursText(context, summary),
                    ),
                  Text(
                    placeHoursText(context, summary),
                    style: text.bodyMedium,
                  ),
                  if (checked != null) Text(checked, style: text.bodySmall),
                  if (place.description case final description?) ...[
                    Text(l10n.eventPlaceAbout, style: emphasized.titleMedium),
                    Text(description, style: text.bodyMedium),
                  ],
                  if (place.weeklyHours.isNotEmpty) ...[
                    Text(
                      l10n.eventPlaceWeeklyHours,
                      style: emphasized.titleMedium,
                    ),
                    for (var day = 1; day <= 7; day++)
                      Text(
                        '${DateFormat.EEEE(locale).format(_weekday(day))}: '
                        '${_dayText(context, place.weeklyHours[day])}',
                        style: text.bodyMedium,
                      ),
                  ],
                  if (place.howToGet case final howToGet?) ...[
                    Text(
                      l10n.eventPlaceHowToGet,
                      style: emphasized.titleMedium,
                    ),
                    Text(howToGet, style: text.bodyMedium),
                  ],
                  if (place.tips case final tips?) ...[
                    Text(l10n.eventPlaceTips, style: emphasized.titleMedium),
                    Text(tips, style: text.bodyMedium),
                  ],
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: KezinButton(
            label: l10n.eventPlaceChoose,
            onPressed: onChoose,
          ),
        ),
      ],
    );
  }
}

/// A date that falls on weekday [day] (1 = Monday), for the day's name.
DateTime _weekday(int day) => DateTime(2026, 11, 1 + day);

String _dayText(BuildContext context, List<PlaceInterval>? intervals) =>
    intervals == null || intervals.isEmpty
    ? context.l10n.eventPlaceDayClosed
    : placeIntervalsText(intervals);
