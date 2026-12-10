import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _get = FakeIncidentRemoteDataSource.getOp;

typedef _Kind = AdminIncidentChecklistItemKind;

/// One incident per state of BRQ-13 4.6 and per countdown situation
/// (R10, A14, AC11).
enum _Scenario {
  /// Open, nothing done, the deadline has passed.
  openOverdue(
    AdminIncidentStatus.open,
    overdue: true,
    alerted: true,
  ),

  /// Open, 75 % of the time gone, the authority not notified.
  openOnTime(AdminIncidentStatus.open),

  /// Contained, 75 % alert raised, the authority not notified.
  containedAlerted(
    AdminIncidentStatus.contained,
    done: {_Kind.contain},
    alerted: true,
  ),

  /// Authority notified; the deadline flag is set but notified wins.
  authorityNotified(
    AdminIncidentStatus.authorityNotified,
    classification: AdminIncidentClassification.personalDataBreach,
    done: {_Kind.contain, _Kind.assess, _Kind.notifyAuthority},
    overdue: true,
    alerted: true,
  ),
  usersNotified(
    AdminIncidentStatus.usersNotified,
    classification: AdminIncidentClassification.personalDataBreach,
    done: {
      _Kind.contain,
      _Kind.assess,
      _Kind.notifyAuthority,
      _Kind.notifyUsers,
    },
  ),
  remediated(
    AdminIncidentStatus.remediated,
    classification: AdminIncidentClassification.personalDataBreach,
    done: {
      _Kind.contain,
      _Kind.assess,
      _Kind.notifyAuthority,
      _Kind.notifyUsers,
      _Kind.remediate,
    },
  ),
  closedBreach(
    AdminIncidentStatus.closed,
    classification: AdminIncidentClassification.personalDataBreach,
    done: {
      _Kind.contain,
      _Kind.assess,
      _Kind.notifyAuthority,
      _Kind.notifyUsers,
      _Kind.remediate,
      _Kind.document,
    },
  ),
  closedNotBreach(
    AdminIncidentStatus.closed,
    classification: AdminIncidentClassification.notPersonalDataBreach,
    done: {_Kind.contain, _Kind.assess},
  );

  const _Scenario(
    this.status, {
    this.classification = AdminIncidentClassification.undetermined,
    this.done = const {},
    this.overdue = false,
    this.alerted = false,
  });

  final AdminIncidentStatus status;
  final AdminIncidentClassification classification;
  final Set<_Kind> done;
  final bool overdue;
  final bool alerted;

  bool get closed => status == AdminIncidentStatus.closed;

  /// The authority is notified: the countdown banners go away.
  bool get authorityDone => done.contains(_Kind.notifyAuthority);

  /// Steps that offer "Record step" on an open incident: every open step but
  /// "notify users", which has its own button.
  int get recordButtons => closed
      ? 0
      : _Kind.values
            .where((kind) => !done.contains(kind) && kind != _Kind.notifyUsers)
            .length;

  bool get offersNotifyUsers => !closed && !done.contains(_Kind.notifyUsers);
}

/// Seeds [scenario] and returns the path of the incident.
String Function(AdminFakeEnvironment) _pathOf(_Scenario scenario) =>
    (environment) {
      final fake =
          sl<IncidentRemoteDataSource>() as FakeIncidentRemoteDataSource;
      final id = fake.seedIncident(
        status: scenario.status,
        classification: scenario.classification,
        done: scenario.done,
        overdue: scenario.overdue,
        alerted: scenario.alerted,
      );
      return '/home/compliance/incidents/$id';
    };

const _writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

/// BRQ-13 S5, A14, R6, R10, AC11 and decisions of 208-1 to 208-3: super
/// admin and admin work an incident; each open step offers one action, the
/// countdown banners follow the server's flags, and a closed incident is
/// read-only.
List<ShownWhen<_Scenario>> _matrix(AdminComplianceLocalizations l10n) => [
  ShownWhen(
    'the red overdue banner',
    brq: 'BRQ-13 R10, A14; decision 208-1',
    when: {
      for (final s in _Scenario.values)
        if (s.overdue && !s.authorityDone) s,
    },
    finder: () => find.text(l10n.incidentDeadlineOverdueTitle),
  ),
  ShownWhen(
    'the 75 % warning banner',
    brq: 'BRQ-13 A14; decision 208-1',
    when: {
      for (final s in _Scenario.values)
        if (s.alerted && !s.overdue && !s.authorityDone) s,
    },
    finder: () => find.text(l10n.incidentDeadlineAlertTitle),
  ),
  ShownWhen(
    'the Notify users button',
    brq: 'BRQ-13 S5 step 3, AC11; decision 208-2',
    when: {
      for (final s in _Scenario.values)
        if (s.offersNotifyUsers) s,
    },
    finder: () => pageButton(l10n.incidentNotifyButton),
  ),
  ShownWhen(
    'the Authority notice button',
    brq: 'BRQ-13 S5 step 2, R10; decision 208-2',
    when: {
      for (final s in _Scenario.values)
        if (!s.closed) s,
    },
    finder: () => pageButton(l10n.incidentAuthorityNoticeButton),
  ),
  ShownWhen(
    'the Add note button',
    brq: 'BRQ-13 R6; decision 208-2',
    when: {
      for (final s in _Scenario.values)
        if (!s.closed) s,
    },
    finder: () => pageButton(l10n.incidentLogAddNote),
  ),
  ShownWhen(
    'the Close incident button',
    brq: 'BRQ-13 S5 step 4; decision 208-3',
    when: {
      for (final s in _Scenario.values)
        if (!s.closed) s,
    },
    finder: () => pageButton(l10n.incidentCloseButton),
  ),
  ShownWhen(
    'the closing record',
    brq: 'BRQ-13 S5 step 4, R6; decision 208-3',
    when: {
      for (final s in _Scenario.values)
        if (s.closed) s,
    },
    finder: () => find.text(l10n.incidentClosedSection),
  ),
  ShownWhen(
    'the justification of a non-breach',
    brq: 'BRQ-13 A14; decision 208-3',
    when: {_Scenario.closedNotBreach},
    finder: () => find.text(l10n.incidentFactJustification),
  ),
];

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;

    for (final scenario in _Scenario.values) {
      testWidgets('incident ${scenario.name} for super admin in $code', (
        tester,
      ) async {
        await pumpComplianceScreen(
          tester,
          role: AdminStaffRole.superAdmin,
          pathFor: _pathOf(scenario),
          locale: locale,
        );

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(
          find.text(
            IncidentStatus.values.byName(scenario.status.name).label(l10n),
          ),
          findsWidgets,
        );
        expectShownWhen(_matrix(l10n), scenario);
        expect(
          pageButton(l10n.incidentStepRecord).evaluate().length,
          scenario.recordButtons,
          reason: 'one Record step per open step (decision 208-2)',
        );
        // R6: nothing edits, reopens or deletes an entry, closed or not.
        expect(find.text(l10n.incidentLogTitle), findsOneWidget);
        expect(find.text(l10n.incidentChecklistTitle), findsOneWidget);
      });
    }

    for (final role in AdminStaffRole.values) {
      testWidgets('incident screen for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          pathFor: _pathOf(_Scenario.openOverdue),
          locale: locale,
        );

        if (_writers.contains(role)) {
          expect(find.byType(AdminNotAvailableState), findsNothing);
          expect(pageButton(l10n.incidentCloseButton), findsOneWidget);
        } else {
          expect(find.byType(AdminNotAvailableState), findsOneWidget);
          expect(find.text(l10n.incidentChecklistTitle), findsNothing);
          expect(pageButton(l10n.incidentCloseButton), findsNothing);
          expect(FakeCallControl.instance.calls(_get), 0);
        }
      });
    }
  }

  testWidgets('the countdown banners never show a client-computed deadline', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      pathFor: _pathOf(_Scenario.openOnTime),
    );
    final l10n = textsOf(const Locale('en'));

    // A flagless incident shows no banner, whatever the clock says.
    expect(find.text(l10n.incidentDeadlineOverdueTitle), findsNothing);
    expect(find.text(l10n.incidentDeadlineAlertTitle), findsNothing);
    expect(find.text(l10n.incidentFactAuthorityDeadline), findsOneWidget);
  });

  testWidgets('first load, error with retry, and unknown incident', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      pathFor: _pathOf(_Scenario.openOverdue),
      prepare: (_) => FakeCallControl.instance
        ..hold(_get)
        ..failNext(_get),
    );
    final l10n = textsOf(const Locale('en'));
    expect(find.byType(KezinProgress), findsOneWidget);

    FakeCallControl.instance.release(_get);
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(find.text(l10n.incidentChecklistTitle), findsOneWidget);
  });

  testWidgets('a 403 from the server is the not-available state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      pathFor: _pathOf(_Scenario.openOverdue),
      prepare: (_) => FakeCallControl.instance.failNext(
        _get,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      ),
    );

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });
}
