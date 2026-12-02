abstract final class ClientSafetyConstants {
  /// The address of the complaint channel shown to guests (BRQ-11 A1).
  /// A mock value: the real address comes from the founder (config-todos
  /// M12).
  static const String complaintEmail = 'complaints@kezin.example';

  /// The shortest and longest description of a report or complaint (A2).
  static const int minDescription = 20;
  static const int maxDescription = 1000;
}
