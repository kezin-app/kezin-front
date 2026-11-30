import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One request in the list (BRQ-02 S8 step 2): the type, then the subject
/// and the date, with the status on the right. Rows go one after another
/// without gaps.
class RequestRow extends StatelessWidget implements KezinGroupedRow {
  const RequestRow({required this.item, required this.onTap, super.key});

  final RequestItem item;
  final VoidCallback onTap;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return KezinSettingsRow(
      title: l10n.requestTypeLabel(item.type),
      description: l10n.requestRowSubtitle(
        item.subjectLabel,
        DateFormat.yMMMd(locale).format(item.createdAt.toLocal()),
      ),
      value: l10n.requestStatusLabel(item.statusDetail),
      valueMaxLines: 2,
      onTap: onTap,
    );
  }
}
