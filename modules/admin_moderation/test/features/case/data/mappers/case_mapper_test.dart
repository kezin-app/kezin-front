import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_snapshot_reader.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 11, 27, 10);
  // The fake only supplies realistic response bodies to map.
  final source = FakeCaseRemoteDataSource.withClock(() => now);

  test('maps an opened case with its target, deadlines and actions', () async {
    final detail = (await source.getCase('case-C-2026-0431')).toEntity();

    expect(detail.caseNumber, 'C-2026-0431');
    expect(detail.kind, ReportCaseKind.report);
    expect(detail.status, ReportCaseStatus.triaged);
    expect(detail.severity, ReportSeverity.s2);
    expect(detail.category?.code, 'r6');
    expect(detail.target.type, ReportTargetType.user);
    expect(detail.target.snapshot?.details.about, isNotNull);
    expect(detail.target.snapshot?.images, hasLength(2));
    expect(detail.reporter?.displayName, isNotEmpty);
    expect(detail.assignee?.userId, 'fake-staff-moderator');
    expect(detail.actions.single.type, CaseActionType.hideProfilePhoto);
    expect(detail.actions.single.isInterim, isTrue);
    expect(detail.actions.single.ruleCode, 'R6');
    expect(detail.timeline.map((s) => s.status), [
      ReportCaseStatus.received,
      ReportCaseStatus.triaged,
    ]);
    expect(detail.deadlines.isOverdue, isFalse);
  });

  test('maps a page of cases with its pagination', () async {
    final page = (await source.listCases(
      const CaseListRemoteRequest(
        pageNumber: 1,
        limit: 2,
        caseGroupId: 'group-1',
      ),
    )).toEntity();

    expect(page.items, hasLength(2));
    expect(page.totalItems, 4);
    expect(page.totalPages, 2);
    expect(page.items.first.caseGroupId, 'group-1');
    expect(page.items.first.reporter?.userId, startsWith('fake-user-'));
  });

  group('CaseSnapshotReader', () {
    test('reads an event payload', () {
      final details = CaseSnapshotReader.read({
        'description': 'Open-air meetup',
        'start_at': '2026-12-01T18:00:00Z',
        'place': 'Central Park',
        'state': 'published',
        'history': [
          {'changed_at': '2026-11-25T10:00:00Z', 'summary': 'Time moved'},
        ],
      });

      expect(details.description, 'Open-air meetup');
      expect(details.startsAt, DateTime.utc(2026, 12, 1, 18));
      expect(details.placeName, 'Central Park');
      expect(details.eventState, 'published');
      expect(details.history.single.text, 'Time moved');
      expect(details.history.single.at, DateTime.utc(2026, 11, 25, 10));
    });

    test('reads a message payload with the messages around it', () {
      final details = CaseSnapshotReader.read({
        'text': 'See you',
        'messages': [
          {'sender': 'A', 'text': 'Where?', 'is_reported': false},
          {'sender': 'B', 'text': 'See you', 'is_reported': true},
        ],
      });

      expect(details.text, 'See you');
      expect(details.messages.map((m) => m.isReported), [false, true]);
      expect(details.messages.last.senderName, 'B');
    });

    test('reads an invitation payload', () {
      final details = CaseSnapshotReader.read({
        'text': 'Join us',
        'sender': 'Marat',
        'event_title': 'Picnic',
      });

      expect(details.senderName, 'Marat');
      expect(details.eventTitle, 'Picnic');
    });

    test('leaves out keys of the wrong type and empty strings', () {
      final details = CaseSnapshotReader.read({
        'description': 42,
        'place': '',
        'start_at': 'not a date',
        'history': 'nope',
        'messages': [
          'not a map',
          {'sender': 'A'},
        ],
      });

      expect(details.isEmpty, isTrue);
    });

    test('an empty payload has no details', () {
      expect(CaseSnapshotReader.read(const {}).isEmpty, isTrue);
    });
  });
}
