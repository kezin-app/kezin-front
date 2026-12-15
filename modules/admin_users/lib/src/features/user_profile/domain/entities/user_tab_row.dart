import 'package:equatable/equatable.dart';

/// One row of a profile list. Only what the list shows: a title, a second
/// line, a status text key and a time; never a phone or a profile link.
final class UserTabRow extends Equatable {
  const UserTabRow({
    required this.id,
    required this.title,
    required this.at,
    this.subtitle,
    this.status,
    this.caseId,
    this.eventId,
  });

  final String id;
  final String title;
  final String? subtitle;

  /// The server's status value (`going`, `published`, `received`), shown
  /// as readable text by the screen.
  final String? status;
  final DateTime at;

  /// The case a report row opens.
  final String? caseId;

  /// The event an event row opens.
  final String? eventId;

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    status,
    at,
    caseId,
    eventId,
  ];
}
