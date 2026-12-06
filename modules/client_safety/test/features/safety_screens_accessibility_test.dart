import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/presentation/blocs/block_confirmation/block_confirmation_bloc.dart';
import 'package:client_safety/src/features/blocks/presentation/blocs/blocked_users/blocked_users_bloc.dart';
import 'package:client_safety/src/features/blocks/presentation/screens/block_confirmation_screen.dart';
import 'package:client_safety/src/features/blocks/presentation/screens/blocked_users_screen.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/appeal_form/appeal_form_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/automated_decision/automated_decision_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/guest_complaint/guest_complaint_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/moderation_decision/moderation_decision_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_case/report_case_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_form/report_form_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/screens/appeal_form_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/automated_decision_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/guest_complaint_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/moderation_decision_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/report_case_screen.dart';
import 'package:client_safety/src/features/reports/presentation/screens/report_form_screen.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../design_system/test/support/package_assets.dart';

class _MockReportFormBloc extends Mock implements ReportFormBloc {}

class _MockGuestComplaintBloc extends Mock implements GuestComplaintBloc {}

class _MockAppealFormBloc extends Mock implements AppealFormBloc {}

class _MockReportCaseBloc extends Mock implements ReportCaseBloc {}

class _MockModerationDecisionBloc extends Mock
    implements ModerationDecisionBloc {}

class _MockAutomatedDecisionBloc extends Mock
    implements AutomatedDecisionBloc {}

class _MockBlockedUsersBloc extends Mock implements BlockedUsersBloc {}

class _MockBlockConfirmationBloc extends Mock
    implements BlockConfirmationBloc {}

final _at = DateTime.utc(2030, 6, 12, 10);

const _categories = [
  ReportCategory(
    code: 'harassment',
    label: 'Harassment or threats',
    showsEmergencyHint: true,
    allowsImageRightsClaim: false,
  ),
  ReportCategory(
    code: 'spam',
    label: 'Spam or scam',
    showsEmergencyHint: false,
    allowsImageRightsClaim: false,
  ),
];

const _eventReport = ReportTarget(
  kind: ReportTargetKind.event,
  targetId: 'e-1',
  subject: 'Board games at the café',
);

final _case = ReportCase(
  caseId: 'case-1',
  caseNumber: 'K-1042',
  targetTitle: 'Board games at the café',
  categoryLabel: 'Harassment or threats',
  description: 'The organizer sent rude messages in the chat.',
  status: 'in_review',
  createdAt: _at,
  dueAt: _at.add(const Duration(days: 3)),
  timeline: [
    ReportCaseStep(status: 'received', at: _at),
    ReportCaseStep(status: 'in_review', at: _at.add(const Duration(hours: 4))),
  ],
  canAppeal: false,
);

final _moderation = ModerationDecision(
  decisionId: 'd-1',
  title: 'Your event was hidden',
  ruleTitle: 'Respectful communication',
  ruleCode: '4.2',
  facts: 'Three participants reported insults in the event description.',
  decidedAt: _at,
  endsAt: _at.add(const Duration(days: 7)),
  canAppeal: true,
  appealUntil: _at.add(const Duration(days: 14)),
);

final _automated = AutomatedDecision(
  decisionId: 'a-1',
  title: 'Joining is paused',
  explanation: 'You missed several events you had joined.',
  metricLabel: 'Missed events',
  comparisonText: '3 of the last 5 events',
  howToLift: 'Attend the events you join; the pause ends on its date.',
  appliedAt: _at,
  endsAt: _at.add(const Duration(days: 7)),
  isLifted: false,
  canAppeal: true,
);

final _blocked = [
  BlockedUser(userId: 'u-1', name: 'Aigerim Sadykova', blockedAt: _at),
  BlockedUser(userId: 'u-2', name: 'Dauren Nurlanov', blockedAt: _at),
];

/// Provides a mocktail [bloc] that stays in [state].
Widget _withBloc<B extends BlocBase<S>, S>(B bloc, S state, Widget child) {
  when(() => bloc.state).thenReturn(state);
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(bloc.close).thenAnswer((_) async {});
  return BlocProvider<B>.value(value: bloc, child: child);
}

final _screens = <String, Widget Function()>{
  'report form': () => _withBloc<ReportFormBloc, ReportFormState>(
    _MockReportFormBloc(),
    const ReportFormState(
      idempotencyKey: 'k-1',
      loadStatus: StateStatus.success(),
      categories: _categories,
      categoryCode: 'harassment',
      description: 'The organizer sent rude messages in the chat.',
    ),
    ReportFormScreen(
      kind: _eventReport.kind.name,
      targetId: _eventReport.targetId,
      subject: _eventReport.subject,
    ),
  ),
  'guest complaint': () => _withBloc<GuestComplaintBloc, GuestComplaintState>(
    _MockGuestComplaintBloc(),
    const GuestComplaintState(
      loadStatus: StateStatus.success(),
      categories: _categories,
      categoryCode: 'spam',
      email: 'guest@example.com',
    ),
    GuestComplaintScreen(
      kind: _eventReport.kind.name,
      targetId: _eventReport.targetId,
      subject: _eventReport.subject,
    ),
  ),
  'appeal form': () => _withBloc<AppealFormBloc, AppealFormState>(
    _MockAppealFormBloc(),
    const AppealFormState(idempotencyKey: 'k-2'),
    const AppealFormScreen(appealCaseId: 'd-1'),
  ),
  'report case': () => _withBloc<ReportCaseBloc, ReportCaseState>(
    _MockReportCaseBloc(),
    ReportCaseState(status: const StateStatus.success(), reportCase: _case),
    const ReportCaseScreen(caseId: 'case-1'),
  ),
  'moderation decision': () =>
      _withBloc<ModerationDecisionBloc, ModerationDecisionState>(
        _MockModerationDecisionBloc(),
        ModerationDecisionState(
          status: const StateStatus.success(),
          decision: _moderation,
        ),
        const ModerationDecisionScreen(decisionId: 'd-1'),
      ),
  'automated decision': () =>
      _withBloc<AutomatedDecisionBloc, AutomatedDecisionState>(
        _MockAutomatedDecisionBloc(),
        AutomatedDecisionState(
          status: const StateStatus.success(),
          decision: _automated,
        ),
        const AutomatedDecisionScreen(decisionId: 'a-1'),
      ),
  'blocked users': () => _withBloc<BlockedUsersBloc, BlockedUsersState>(
    _MockBlockedUsersBloc(),
    BlockedUsersState(status: const StateStatus.success(), users: _blocked),
    const BlockedUsersScreen(),
  ),
  'block confirmation': () =>
      _withBloc<BlockConfirmationBloc, BlockConfirmationState>(
        _MockBlockConfirmationBloc(),
        const BlockConfirmationState(),
        const BlockConfirmationScreen(
          userId: 'u-1',
          name: 'Aigerim Sadykova',
        ),
      ),
};

void main() {
  usePackageAssets();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: dark ? KezinTheme.dark() : KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientSafetyLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientSafetyLocalizations.supportedLocales,
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('accessibility (NFR-06)', () {
    for (final MapEntry(key: name, value: build) in _screens.entries) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$name meets the guidelines ($theme)', (tester) async {
          await pump(tester, build(), dark: dark);
          // The loaded content, not a load state.
          expect(find.byType(KezinStateView), findsNothing);
          expect(find.byType(KezinAnswerPage), findsNothing);

          await expectAccessibilityGuidelines(tester);
        });
      }

      testWidgets('$name reflows at 200 % text on a phone width', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, build());
        tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  });
}
