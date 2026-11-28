import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_options.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/case_fixtures.dart';

ActionRequest _request(
  CaseActionType type, {
  String? rule,
  String? reason,
  int? days,
  CaseRestrictionKind? kind,
  int? round,
}) => ActionRequest(
  caseId: 'case-1',
  type: type,
  targetType: ReportTargetType.user,
  targetId: 'user-1',
  ruleCode: rule,
  reason: reason,
  durationDays: days,
  restrictionKind: kind,
  reviewRound: round,
);

CaseTarget _target(ReportTargetType type, {bool owner = true}) => CaseTarget(
  type: type,
  id: 'target-1',
  owner: owner ? ownerPerson : null,
);

Set<CaseActionType> _types(List<ActionChoice> choices) => {
  for (final choice in choices) choice.type,
};

void main() {
  group('ModerationRule', () {
    test('lists P1 to P19 then R1 to R17', () {
      final codes = [for (final rule in ModerationRule.all) rule.code];
      expect(codes.length, 36);
      expect(codes.first, 'P1');
      expect(codes[18], 'P19');
      expect(codes[19], 'R1');
      expect(codes.last, 'R17');
      expect(ModerationRule.byCode('P19')?.kind, ModerationRuleKind.community);
      expect(ModerationRule.byCode('R3')?.kind, ModerationRuleKind.category);
      expect(ModerationRule.byCode('P20'), isNull);
      expect(ModerationRule.byCode(null), isNull);
    });
  });

  group('ActionRules.validate', () {
    for (final type in CaseActionType.values) {
      if (type == CaseActionType.approveEvent ||
          type == CaseActionType.restore) {
        continue;
      }
      test('${type.name} needs a rule and a reason', () {
        final errors = ActionRules.validate(
          _request(type, days: 14, kind: .invitationCooldown),
        );
        expect(errors, contains(ActionFieldError.ruleMissing));
        expect(errors, contains(ActionFieldError.reasonMissing));
      });
    }

    test('approve_event and restore need neither', () {
      expect(
        ActionRules.validate(_request(CaseActionType.approveEvent, round: 1)),
        isEmpty,
      );
      expect(ActionRules.validate(_request(CaseActionType.restore)), isEmpty);
    });

    test('an approval or a decline of an event needs the review round', () {
      expect(
        ActionRules.validate(_request(CaseActionType.approveEvent)),
        {ActionFieldError.reviewRoundMissing},
      );
      expect(
        ActionRules.validate(
          _request(CaseActionType.declineEvent, rule: 'P19', reason: 'Dating'),
        ),
        {ActionFieldError.reviewRoundMissing},
      );
      expect(
        ActionRules.validate(
          _request(
            CaseActionType.declineEvent,
            rule: 'P19',
            reason: 'Dating',
            round: 2,
          ),
        ),
        isEmpty,
      );
    });

    test('a blank reason and an unknown rule count as missing', () {
      final errors = ActionRules.validate(
        _request(CaseActionType.warn, rule: 'P20', reason: '   '),
      );
      expect(errors, {
        ActionFieldError.ruleMissing,
        ActionFieldError.reasonMissing,
      });
    });

    test('a warning with a rule and a reason is valid', () {
      expect(
        ActionRules.validate(
          _request(CaseActionType.warn, rule: 'P6', reason: 'Fraud'),
        ),
        isEmpty,
      );
    });

    test('restrict takes 7 to 30 days and a kind', () {
      Set<ActionFieldError> check(int? days, CaseRestrictionKind? kind) =>
          ActionRules.validate(
            _request(
              CaseActionType.restrict,
              rule: 'P15',
              reason: 'Spam',
              days: days,
              kind: kind,
            ),
          );
      const kind = CaseRestrictionKind.approvalOnlyJoining;
      expect(check(7, kind), isEmpty);
      expect(check(30, kind), isEmpty);
      expect(check(6, kind), {ActionFieldError.durationInvalid});
      expect(check(31, kind), {ActionFieldError.durationInvalid});
      expect(check(null, kind), {ActionFieldError.durationInvalid});
      expect(check(14, null), {ActionFieldError.restrictionKindMissing});
    });

    test('suspend takes 7 to 90 days', () {
      Set<ActionFieldError> check(int? days) => ActionRules.validate(
        _request(
          CaseActionType.suspend,
          rule: 'P12',
          reason: 'Threats',
          days: days,
        ),
      );
      expect(check(7), isEmpty);
      expect(check(90), isEmpty);
      expect(check(91), {ActionFieldError.durationInvalid});
      expect(check(6), {ActionFieldError.durationInvalid});
    });

    test('the P19 follow-up suspension takes 7 to 30 days', () {
      final request = _request(
        CaseActionType.suspend,
        rule: 'P19',
        reason: 'Dating event',
        days: 45,
      );
      expect(ActionRules.validate(request), isEmpty);
      expect(
        ActionRules.validate(
          request,
          durationOverride: ActionRules.p19SuspendDuration,
        ),
        {ActionFieldError.durationInvalid},
      );
    });

    test('other types take no duration', () {
      expect(ActionRules.durationOf(CaseActionType.ban), isNull);
      expect(ActionRules.durationOf(CaseActionType.warn), isNull);
      expect(
        ActionRules.validate(
          _request(CaseActionType.ban, rule: 'P1', reason: 'Violence'),
        ),
        isEmpty,
      );
    });
  });

  group('ActionOptions.forTarget', () {
    test('an event offers content, event and account actions', () {
      final choices = ActionOptions.forTarget(_target(ReportTargetType.event));
      expect(_types(choices), {
        CaseActionType.hideContent,
        CaseActionType.removeContent,
        CaseActionType.unpublishEvent,
        CaseActionType.cancelEvent,
        CaseActionType.warn,
        CaseActionType.restrict,
        CaseActionType.suspend,
        CaseActionType.ban,
      });
      // Content actions apply to the event, account actions to its owner.
      expect(choices.first.targetType, ReportTargetType.event);
      expect(choices.first.targetId, 'target-1');
      expect(choices.last.targetType, ReportTargetType.user);
      expect(choices.last.targetId, ownerPerson.userId);
    });

    test('a message and a photo can be hidden or removed', () {
      for (final type in [ReportTargetType.message, ReportTargetType.photo]) {
        expect(
          _types(ActionOptions.forTarget(_target(type, owner: false))),
          {CaseActionType.hideContent, CaseActionType.removeContent},
        );
      }
    });

    test('an avatar or a cover photo is hidden as a profile photo', () {
      for (final type in [
        ReportTargetType.avatar,
        ReportTargetType.coverPhoto,
      ]) {
        final choices = ActionOptions.forTarget(_target(type, owner: false));
        expect(_types(choices), {CaseActionType.hideProfilePhoto});
        expect(choices.single.targetType, type);
      }
    });

    test('a user offers only account actions', () {
      expect(
        _types(ActionOptions.forTarget(_target(ReportTargetType.user))),
        {
          CaseActionType.warn,
          CaseActionType.restrict,
          CaseActionType.suspend,
          CaseActionType.ban,
        },
      );
    });

    test('a platform case without an owner has nothing to act on', () {
      expect(
        ActionOptions.forTarget(
          _target(ReportTargetType.platform, owner: false),
        ),
        isEmpty,
      );
    });

    test(
      'an interim measure is hide content, hide profile photo or suspend',
      () {
        expect(
          _types(
            ActionOptions.forTarget(
              _target(ReportTargetType.event),
              interim: true,
            ),
          ),
          {CaseActionType.hideContent, CaseActionType.suspend},
        );
        expect(
          _types(
            ActionOptions.forTarget(
              _target(ReportTargetType.avatar),
              interim: true,
            ),
          ),
          {CaseActionType.hideProfilePhoto, CaseActionType.suspend},
        );
      },
    );
  });
}
