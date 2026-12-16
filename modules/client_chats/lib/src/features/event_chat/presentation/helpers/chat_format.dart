import 'package:intl/intl.dart';

/// Kazakhstan time (UTC+5), the zone every time of the app is shown in.
DateTime almatyTime(DateTime utc) => utc.toUtc().add(const Duration(hours: 5));

String chatTimeLabel(DateTime createdAt) =>
    DateFormat.Hm().format(almatyTime(createdAt));

String chatDateLabel(DateTime value, String locale) =>
    DateFormat.yMMMMd(locale).format(almatyTime(value));
