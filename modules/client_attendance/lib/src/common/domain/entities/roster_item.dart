import 'package:equatable/equatable.dart';

/// One row of «Кто был» (BRQ-06 S2 step 1, R4, R11): a person with the check
/// state and the methods that recorded them (`qr`, `checkoff`, `moderator`,
/// `author`; plain strings so an unknown method never fails the screen).
class RosterItem extends Equatable {
  const RosterItem({
    required this.userId,
    required this.displayName,
    required this.isOrganizer,
    required this.attended,
    required this.locked,
    required this.editable,
    required this.methods,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final bool isOrganizer;
  final bool attended;

  /// The Organizer's own row: ticked and cannot be unticked (R11).
  final bool locked;

  /// False after end + 24 h or for the locked row (A7, AC6).
  final bool editable;
  final Set<String> methods;

  /// The record was made by a scan: removing it needs a confirmation (S3
  /// step 1, AC13).
  bool get hasQrRecord => methods.contains('qr');

  RosterItem copyWith({bool? attended, Set<String>? methods}) => RosterItem(
    userId: userId,
    displayName: displayName,
    avatarUrl: avatarUrl,
    isOrganizer: isOrganizer,
    attended: attended ?? this.attended,
    locked: locked,
    editable: editable,
    methods: methods ?? this.methods,
  );

  @override
  List<Object?> get props => [
    userId,
    displayName,
    avatarUrl,
    isOrganizer,
    attended,
    locked,
    editable,
    methods,
  ];
}

/// A page of «Кто был» rows.
class RosterPage extends Equatable {
  const RosterPage({required this.items, required this.hasNext});

  final List<RosterItem> items;
  final bool hasNext;

  @override
  List<Object?> get props => [items, hasNext];
}
