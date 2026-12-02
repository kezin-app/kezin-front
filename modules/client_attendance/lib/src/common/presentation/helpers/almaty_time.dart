/// Kazakhstan's Almaty time is UTC+5 all year (no daylight saving).
const Duration _almatyOffset = Duration(hours: 5);

/// [time] on the Almaty wall clock, as a plain (non-UTC) date time, so the
/// localized formats print it as people there read it.
DateTime almatyTime(DateTime time) => time.toUtc().add(_almatyOffset);
