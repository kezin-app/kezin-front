import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A notification preference in a `KezinListGroup`: a settings row with
/// the switch accessory.
/// The whole row toggles the switch; while [loading] the row ignores taps
/// and shows the spinner instead of the switch.
class UserPreferencesNotificationSwitchCard extends StatelessWidget
    implements KezinGroupedRow {
  const UserPreferencesNotificationSwitchCard({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
    this.loading = false,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool loading;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) {
    return KezinSettingsRow(
      title: title,
      accessory: KezinSettingsAccessory.toggle,
      selected: value,
      onSwitchChanged: onChanged,
      loading: loading,
    );
  }
}
