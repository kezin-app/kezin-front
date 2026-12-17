import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/calendar/calendar_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/parameters/parameters_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/calendar_section.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/parameters_section.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// Server parameters and the working-day calendar, one at a time under a
/// switch. A `403` on both is the "not available" state.
class ServerConfigView extends StatefulWidget {
  const ServerConfigView({super.key});

  @override
  State<ServerConfigView> createState() => _ServerConfigViewState();
}

class _ServerConfigViewState extends State<ServerConfigView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parameters = context.watch<ParametersBloc>().state;
    final calendar = context.watch<CalendarBloc>().state;
    if ((parameters.failure?.isForbidden ?? false) &&
        (calendar.failure?.isForbidden ?? false)) {
      return const Center(child: AdminNotAvailableState());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        AdminPageHeader(
          onBack: () => context.router.maybePop(),
          title: l10n.serverConfigTitle,
          description: l10n.complianceEntryServerConfigDescription,
        ),
        DsTabs(
          layout: DsTabsLayout.scrollable,
          semanticLabel: l10n.serverConfigTitle,
          tabs: [
            DsTab(label: l10n.serverConfigTabParameters),
            DsTab(label: l10n.serverConfigTabCalendar),
          ],
          selectedIndex: _tab,
          onChanged: (index) => setState(() => _tab = index),
        ),
        Expanded(
          child: _tab == 0
              ? const ParametersSection()
              : const CalendarSection(),
        ),
      ],
    );
  }
}
