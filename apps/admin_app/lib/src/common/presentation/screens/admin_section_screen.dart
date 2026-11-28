import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/extensions/admin_section_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// A section of the shell whose module is not built yet: a clear "coming
/// soon" state. A module that is built registers its own route under the
/// same path segment before this catch-all, so nothing else changes. An
/// address that matches no section shows "Page not found". The role check
/// is the shell's `AdminSectionGate`, which never builds this screen for a
/// section the role cannot use.
@RoutePage()
class AdminSectionScreen extends StatelessWidget {
  const AdminSectionScreen({
    @PathParam('section') required this.section,
    super.key,
  });

  /// The path segment under `/home`.
  final String section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final known = AdminSection.fromSegment(section);
    return Center(
      child: known == null
          ? KezinStateView(
              title: l10n.pageNotFoundTitle,
              description: l10n.pageNotFoundDescription,
            )
          : KezinStateView(
              title: l10n.sectionComingSoonTitle(known.label(l10n)),
              description: l10n.sectionComingSoonDescription,
            ),
    );
  }
}
