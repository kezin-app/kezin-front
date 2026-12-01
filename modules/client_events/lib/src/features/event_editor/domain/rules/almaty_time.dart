/// Kazakhstan's Almaty time is UTC+5 all year (no daylight saving).
const Duration almatyOffset = Duration(hours: 5);

/// [utc] on the Almaty wall clock, as a plain (non-UTC) date time.
DateTime toAlmatyWallTime(DateTime utc) {
  final wall = utc.toUtc().add(almatyOffset);
  return DateTime(wall.year, wall.month, wall.day, wall.hour, wall.minute);
}

/// The UTC instant of an Almaty wall-clock date time (its fields are read
/// as Almaty time, whatever its zone flag says).
DateTime fromAlmatyWallTime(DateTime wall) => DateTime.utc(
  wall.year,
  wall.month,
  wall.day,
  wall.hour,
  wall.minute,
).subtract(almatyOffset);
