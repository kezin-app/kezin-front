import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:equatable/equatable.dart';

/// What «Готово» changes (BRQ-06 S2 step 2, S3 step 1): the people to tick
/// and to untick, and whether an untick removes a record made by a scan.
class CheckOffChange extends Equatable {
  const CheckOffChange({
    required this.mark,
    required this.unmark,
    required this.removesQrRecord,
  });

  final List<String> mark;
  final List<String> unmark;

  /// An untick removes a record that holds method `qr`: the server needs
  /// `confirm_qr_removal` (AC13).
  final bool removesQrRecord;

  bool get isEmpty => mark.isEmpty && unmark.isEmpty;

  @override
  List<Object?> get props => [mark, unmark, removesQrRecord];
}

/// The change from [items] (as the server has them) to the [ticked] people.
/// The Organizer's locked row and rows that are not editable never change
/// (R11, A7).
CheckOffChange diffCheckOff(List<RosterItem> items, Set<String> ticked) {
  final mark = <String>[];
  final unmark = <String>[];
  var removesQrRecord = false;
  for (final item in items) {
    if (item.locked || !item.editable) continue;
    final wanted = ticked.contains(item.userId);
    if (wanted && !item.attended) mark.add(item.userId);
    if (!wanted && item.attended) {
      unmark.add(item.userId);
      if (item.hasQrRecord) removesQrRecord = true;
    }
  }
  return CheckOffChange(
    mark: mark,
    unmark: unmark,
    removesQrRecord: removesQrRecord,
  );
}

/// The rows after the server accepted [change]: a ticked person gets the
/// method `checkoff` (added to a `qr` record: one record, both methods, A3,
/// AC3); an unticked person has no record left.
List<RosterItem> applyCheckOff(List<RosterItem> items, CheckOffChange change) =>
    [
      for (final item in items)
        if (change.mark.contains(item.userId))
          item.copyWith(attended: true, methods: {...item.methods, 'checkoff'})
        else if (change.unmark.contains(item.userId))
          item.copyWith(attended: false, methods: const {})
        else
          item,
    ];

/// The people ticked on [items] before any change.
Set<String> attendedIds(List<RosterItem> items) => {
  for (final item in items)
    if (item.attended) item.userId,
};
