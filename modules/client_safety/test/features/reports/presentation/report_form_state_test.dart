import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_form/report_form_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _r13 = ReportCategory(
  code: 'r13',
  label: 'My image is published without consent',
  showsEmergencyHint: false,
  allowsImageRightsClaim: true,
);
const _r16 = ReportCategory(
  code: 'r16',
  label: 'Other',
  showsEmergencyHint: false,
  allowsImageRightsClaim: false,
);

ReportFormState _state(String? code) => ReportFormState(
  idempotencyKey: 'k',
  categories: const [_r13, _r16],
  categoryCode: code,
);

void main() {
  group('image-rights question (BRQ-11 S5 step 1, R13)', () {
    test('asked on an image target under a category that allows it', () {
      for (final kind in [
        ReportTargetKind.photo,
        ReportTargetKind.avatar,
        ReportTargetKind.coverPhoto,
      ]) {
        expect(_state('r13').asksDepicted(kind), isTrue, reason: '$kind');
      }
    });

    test('not asked under another category or without one', () {
      expect(_state('r16').asksDepicted(ReportTargetKind.photo), isFalse);
      expect(_state(null).asksDepicted(ReportTargetKind.photo), isFalse);
    });

    test('not asked on a target that is not an image', () {
      for (final kind in [
        ReportTargetKind.event,
        ReportTargetKind.user,
        ReportTargetKind.message,
      ]) {
        expect(_state('r13').asksDepicted(kind), isFalse, reason: '$kind');
      }
    });
  });
}
