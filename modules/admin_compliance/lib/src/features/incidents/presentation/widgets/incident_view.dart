import 'package:admin_compliance/src/common/config/router/admin_compliance_router.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/back_to_list_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_work_sections.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// One incident: its facts and the countdown to the authority deadline
/// (BRQ-13 S5 steps 1-2, R10, A14, AC11). The deadline, the overdue flag and
/// the 75 % alert time are the server's; the screen never computes them. It
/// has no edit, reopen or delete control (R6).
class IncidentView extends StatelessWidget {
  const IncidentView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<IncidentBloc, IncidentState>(
      builder: (context, state) {
        final incident = state.incident;
        final failure = state.failure;
        if (incident == null) {
          if (failure != null && failure.isForbidden) {
            return const Center(child: AdminNotAvailableState());
          }
          if (failure != null && failure.isIncidentMissing) {
            return Center(
              child: KezinStateView(
                illustration: StatusIllustration.empty,
                title: l10n.incidentNotFoundTitle,
                description: l10n.incidentNotFoundDescription,
                actionLabel: l10n.incidentNotFoundBack,
                expandAction: false,
                onAction: () => context.backTo(
                  AdminIncidentsRoute.name,
                  const AdminIncidentsRoute(),
                ),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              KezinAdminPageHeader(
                onBack: () => context.router.maybePop(),
                backLabel: l10n.incidentsTitle,
                title: l10n.incidentsTitle,
              ),
              Expanded(
                child: failure == null
                    ? Center(
                        child: KezinProgress(
                          semanticLabel: l10n.incidentLoading,
                        ),
                      )
                    : KezinStateView(
                        illustration: StatusIllustration.empty,
                        title: failure is NoConnectionFailure
                            ? l10n.complianceOfflineTitle
                            : l10n.complianceErrorTitle,
                        description: failure.incidentMessage(l10n),
                        actionLabel: l10n.complianceRetry,
                        onAction: () => context.read<IncidentBloc>().add(
                          const IncidentRefreshedEvent(),
                        ),
                      ),
              ),
            ],
          );
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              KezinAdminPageHeader(
                onBack: () => context.router.maybePop(),
                backLabel: l10n.incidentsTitle,
                title: '${incident.summary.number}: ${incident.summary.title}',
                documentTitle: incident.summary.number,
                labels: [
                  KezinStatusLabel(
                    label: incident.summary.status.label(l10n),
                    tone: incident.summary.status.tone,
                  ),
                ],
              ),
              if (IncidentDeadlineBanner.isShownFor(incident))
                IncidentDeadlineBanner(incident: incident),
              IncidentFacts(incident: incident),
              IncidentWorkSections(incident: incident),
            ],
          ),
        );
      },
    );
  }
}

/// The countdown state of an incident from the server's fields: overdue, or
/// 75 % reached without the authority notified. Nothing when neither.
class IncidentDeadlineBanner extends StatelessWidget {
  const IncidentDeadlineBanner({required this.incident, super.key});

  /// Whether there is something to say, so the page leaves no empty gap.
  static bool isShownFor(Incident incident) =>
      incident.authorityNotifiedAt == null &&
      (incident.summary.isAuthorityOverdue || incident.alerted75At != null);

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deadline = ComplianceFormatter(
      l10n,
    ).dateTime(incident.summary.authorityDueAt);
    final notified = incident.authorityNotifiedAt != null;
    if (incident.summary.isAuthorityOverdue && !notified) {
      return KezinBanner(
        tone: KezinBannerTone.error,
        title: l10n.incidentDeadlineOverdueTitle,
        message: l10n.incidentDeadlineOverdueMessage(deadline),
      );
    }
    if (incident.alerted75At != null && !notified) {
      return KezinBanner(
        tone: KezinBannerTone.warning,
        title: l10n.incidentDeadlineAlertTitle,
        message: l10n.incidentDeadlineAlertMessage(deadline),
      );
    }
    return const SizedBox.shrink();
  }
}

/// The facts of an incident.
class IncidentFacts extends StatelessWidget {
  const IncidentFacts({required this.incident, super.key});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ComplianceFormatter(l10n);
    final dash = l10n.complianceNone;
    final summary = incident.summary;
    final consequences = incident.consequences;
    String time(DateTime? value) =>
        value == null ? l10n.incidentFactNotYet : format.dateTime(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinCaseFacts(
          facts: [
            KezinCaseFact(
              label: l10n.incidentFactClassification,
              value: summary.classification.label(l10n),
            ),
            KezinCaseFact(
              label: l10n.incidentFactDiscovered,
              value: format.dateTime(summary.discoveredAt),
            ),
            KezinCaseFact(
              label: l10n.incidentFactAuthorityDeadline,
              value: format.dateTime(summary.authorityDueAt),
              isAlert: summary.isAuthorityOverdue,
            ),
            KezinCaseFact(
              label: l10n.incidentFactAuthorityNotified,
              value: time(incident.authorityNotifiedAt),
            ),
            KezinCaseFact(
              label: l10n.incidentFactUsersNotified,
              value: time(incident.usersNotifiedAt),
            ),
            KezinCaseFact(
              label: l10n.incidentFactAlert,
              value: time(incident.alerted75At),
            ),
            KezinCaseFact(
              label: l10n.incidentFactRegistered,
              value: format.dateTime(incident.registeredAt),
            ),
            KezinCaseFact(
              label: l10n.incidentFactRegisteredBy,
              value: incident.registeredBy.displayName,
            ),
            KezinCaseFact(
              label: l10n.incidentFactResponsible,
              value: incident.responsiblePerson,
            ),
            KezinCaseFact(
              label: l10n.incidentFactSystems,
              value: incident.systems.join(', '),
            ),
            KezinCaseFact(
              label: l10n.incidentFactCategories,
              value: incident.dataCategories.isEmpty
                  ? dash
                  : incident.dataCategories.join(', '),
            ),
            KezinCaseFact(
              label: l10n.incidentFactSubjects,
              value: incident.subjectsCountEstimate?.toString() ?? dash,
            ),
          ],
        ),
        KezinCaseSection(
          title: l10n.incidentFactDescription,
          child: SelectionArea(
            child: Text(
              incident.description,
              style: context.kezinText.bodyMedium,
            ),
          ),
        ),
        if (consequences != null)
          KezinCaseSection(
            title: l10n.incidentFactConsequences,
            child: SelectionArea(
              child: Text(consequences, style: context.kezinText.bodyMedium),
            ),
          ),
      ],
    );
  }
}
