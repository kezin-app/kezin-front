import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';

/// Reads the snapshot's free-form `payload` tolerantly: a key of the wrong
/// type or a missing key is left out, never an error.
abstract final class CaseSnapshotReader {
  static CaseSnapshotDetails read(Map<String, Object?> payload) =>
      CaseSnapshotDetails(
        description: _string(payload['description']),
        startsAt: _time(payload['start_at']),
        placeName: _string(payload['place']),
        about: _string(payload['about']),
        text: _string(payload['text']),
        senderName: _string(payload['sender']),
        eventTitle: _string(payload['event_title']),
        eventState: _string(payload['state']),
        history: [
          for (final line in _list(payload['history']))
            if (_string(line['summary']) case final summary?)
              CaseSnapshotLine(text: summary, at: _time(line['changed_at'])),
        ],
        messages: [
          for (final message in _list(payload['messages']))
            if (_string(message['text']) case final text?)
              CaseSnapshotMessage(
                text: text,
                isReported: message['is_reported'] == true,
                senderName: _string(message['sender']),
                sentAt: _time(message['sent_at']),
              ),
        ],
      );

  static String? _string(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static List<Map<String, Object?>> _list(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is Map<String, Object?>) item,
        ]
      : const [];
}
