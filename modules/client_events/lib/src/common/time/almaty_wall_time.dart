/// Kazakhstan's Almaty time is UTC+5 all year (no daylight saving).
const Duration almatyUtcOffset = Duration(hours: 5);

/// [utc] on the Almaty wall clock, as a plain (non-UTC) date time, so the
/// localized formats print it as people there read it.
DateTime almatyWallTime(DateTime utc) {
  final wall = utc.toUtc().add(almatyUtcOffset);
  return DateTime(wall.year, wall.month, wall.day, wall.hour, wall.minute);
}

/// The UTC instant of an Almaty wall-clock date time (its fields are read as
/// Almaty time, whatever its zone flag says).
DateTime fromAlmatyWall(DateTime wall) => DateTime.utc(
  wall.year,
  wall.month,
  wall.day,
  wall.hour,
  wall.minute,
).subtract(almatyUtcOffset);
