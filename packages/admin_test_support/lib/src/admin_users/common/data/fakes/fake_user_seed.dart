import 'package:admin_api/admin_api.dart';

/// One seeded account of the fake users server. The full [phone] stays here:
/// the list answers with its last four digits only (BRQ-13 R7).
class FakeUserRecord {
  const FakeUserRecord({
    required this.userId,
    required this.displayName,
    required this.phone,
    required this.status,
    required this.createdAt,
  });

  final String userId;
  final String? displayName;
  final String? phone;
  final AccountStatus status;
  final DateTime createdAt;

  AdminUserListItem toListItem() {
    final number = phone;
    return AdminUserListItem(
      userId: userId,
      displayName: displayName,
      avatar: null,
      phoneLast4: number?.substring(number.length - 4),
      status: status,
      role: AdminUserRole.user,
      createdAt: createdAt,
    );
  }
}

/// The seed of the fake users server: 26 accounts in every status, an
/// erased one and two events with their Organizer and participants.
abstract final class FakeUserSeed {
  static String idOf(int number) =>
      '00000000-0000-4000-8000-${number.toString().padLeft(12, '0')}';

  /// An event with an Organizer and two participants (users 1, 2, 3).
  static const eventOne = '11111111-1111-4111-8111-111111111111';

  /// An event with an Organizer and a participant (users 4, 5).
  static const eventTwo = '22222222-2222-4222-8222-222222222222';

  static const eventMembers = <String, List<int>>{
    eventOne: [1, 2, 3],
    eventTwo: [4, 5],
  };

  static const _names = [
    'Aigerim S.',
    'Daniyar K.',
    'Madina B.',
    'Timur A.',
    'Aruzhan N.',
    'Nurlan T.',
    'Dana M.',
    'Yerlan Z.',
    'Aliya R.',
    'Bauyrzhan O.',
    'Kamila S.',
    'Rustem I.',
    'Zarina D.',
    'Askar Y.',
    'Laura E.',
    'Marat G.',
    'Saltanat U.',
    'Olzhas V.',
    'Assel P.',
    'Ilyas B.',
    'Gulnara K.',
    'Sanzhar T.',
    'Elena V.',
    'Dias N.',
    'Anel M.',
    'Alikhan S.',
  ];

  static List<FakeUserRecord> seed(DateTime now) => [
    for (var i = 0; i < _names.length; i++)
      FakeUserRecord(
        userId: idOf(i + 1),
        displayName: i == 24 ? null : _names[i],
        phone: i == 24 ? null : _phoneOf(i + 1),
        status: _statusOf(i + 1),
        createdAt: now.toUtc().subtract(Duration(days: i + 1, hours: i)),
      ),
  ];

  /// The full phone of the seeded user [number], for example `+77010000001`.
  static String phoneOf(int number) => _phoneOf(number);

  static String _phoneOf(int number) =>
      '+77010000${number.toString().padLeft(3, '0')}';

  static AccountStatus _statusOf(int number) => switch (number) {
    4 || 12 => AccountStatus.suspended,
    7 || 19 => AccountStatus.banned,
    10 => AccountStatus.deletionRequested,
    25 => AccountStatus.deleted,
    _ => AccountStatus.active,
  };
}
