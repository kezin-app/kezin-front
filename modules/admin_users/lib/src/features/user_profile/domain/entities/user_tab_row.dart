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
  });

  final String id;
  final String title;
  final String? subtitle;

  /// The server's status value (`going`, `published`, `received`), shown
  /// as readable text by the screen.
  final String? status;
  final DateTime at;

  @override
  List<Object?> get props => [id, title, subtitle, status, at];
}
