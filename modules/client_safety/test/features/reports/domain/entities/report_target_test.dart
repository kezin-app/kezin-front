import 'package:client_safety/src/features/reports/domain/entities/appeal_target.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('ReportTarget.fromPath', () {
    test('parses the kind name and keeps the primitives', () {
      final target = ReportTarget.fromPath(
        kind: ReportTargetKind.message.name,
        targetId: 'm-1',
        authorId: 'u-1',
        authorName: 'Aigerim',
      );

      expect(target.kind, ReportTargetKind.message);
      expect(target.targetId, 'm-1');
      expect(target.authorId, 'u-1');
    });

    test('falls back to the platform for a missing or unknown kind', () {
      expect(ReportTarget.fromPath().kind, ReportTargetKind.platform);
      expect(
        ReportTarget.fromPath(kind: 'nope').kind,
        ReportTargetKind.platform,
      );
    });
  });

  group('AppealTarget.fromPath', () {
    test('parses the subject name', () {
      final target = AppealTarget.fromPath(
        appealCaseId: 'c-1',
        subject: AppealSubject.caseReply.name,
      );

      expect(target.subject, AppealSubject.caseReply);
      expect(target.appealCaseId, 'c-1');
    });

    test('falls back to a moderation decision', () {
      expect(
        AppealTarget.fromPath(appealCaseId: 'c-1', subject: 'x').subject,
        AppealSubject.moderationDecision,
      );
    });
  });
}
