import 'dart:async';

import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_authority_notice_dialog.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_checklist_section.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_close_dialog.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_closing_section.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_notices_section.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_notify_users_dialog.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_step_dialog.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_step_log_section.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The work on an incident: the checklist, the step log and the notices sent
/// (BRQ-13 S5 steps 2-3, R6, R10, AC11). Each action opens its dialog; the
/// updated incident the server answers with replaces the one on the screen.
class IncidentWorkSections extends StatelessWidget {
  const IncidentWorkSections({required this.incident, super.key});

  final Incident incident;

  Future<void> _record(BuildContext context, IncidentStepKind kind) async {
    final bloc = context.read<IncidentBloc>();
    final updated = await IncidentStepDialog.show(
      context,
      incidentId: incident.incidentId,
      kind: kind,
    );
    if (updated != null) bloc.add(IncidentReplacedEvent(updated));
  }

  Future<void> _notifyUsers(BuildContext context) async {
    final bloc = context.read<IncidentBloc>();
    final updated = await IncidentNotifyUsersDialog.show(
      context,
      incidentId: incident.incidentId,
    );
    if (updated != null) bloc.add(IncidentReplacedEvent(updated));
  }

  Future<void> _close(BuildContext context) async {
    final bloc = context.read<IncidentBloc>();
    final closed = await IncidentCloseDialog.show(
      context,
      incident: incident,
      onAlreadyClosed: () => bloc.add(const IncidentRefreshedEvent()),
    );
    if (closed != null) bloc.add(IncidentReplacedEvent(closed));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KezinSpacing.spacing16,
    children: [
      IncidentChecklistSection(
        incident: incident,
        onRecord: (kind) => unawaited(_record(context, kind)),
        onAuthorityNotice: () => unawaited(
          IncidentAuthorityNoticeDialog.show(
            context,
            incidentId: incident.incidentId,
          ),
        ),
        onNotifyUsers: () => unawaited(_notifyUsers(context)),
      ),
      IncidentStepLogSection(
        incident: incident,
        onAddNote: () => unawaited(_record(context, IncidentStepKind.note)),
      ),
      IncidentNoticesSection(incident: incident),
      IncidentClosingSection(
        incident: incident,
        onClose: () => unawaited(_close(context)),
      ),
    ],
  );
}
