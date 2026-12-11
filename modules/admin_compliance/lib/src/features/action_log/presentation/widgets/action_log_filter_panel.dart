import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/widgets/log_date_range_fields.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The filter panel of the action log (BRQ-13 R6, A17, AC13): actor, action,
/// module, object, case, emergency sessions only, and a time range. Choices
/// are kept as a draft and reach the log only on Apply, when an identifier
/// that is not a UUID or a range that ends before it starts is refused.
class ActionLogFilterPanel extends StatefulWidget {
  const ActionLogFilterPanel({
    required this.filter,
    required this.onApply,
    required this.onClose,
    super.key,
  });

  /// The filters now applied.
  final ActionLogFilter filter;
  final ValueChanged<ActionLogFilter> onApply;
  final VoidCallback onClose;

  @override
  State<ActionLogFilterPanel> createState() => _ActionLogFilterPanelState();
}

class _ActionLogFilterPanelState extends State<ActionLogFilterPanel> {
  late final _actor = TextEditingController(text: widget.filter.actorId);
  late final _action = TextEditingController(text: widget.filter.action);
  late final _module = TextEditingController(text: widget.filter.module);
  late final _objectType = TextEditingController(
    text: widget.filter.objectType,
  );
  late final _objectId = TextEditingController(text: widget.filter.objectId);
  late final _caseId = TextEditingController(text: widget.filter.caseId);
  late bool _emergency = widget.filter.emergencyOnly;
  late DateTime? _from = widget.filter.from;
  late DateTime? _to = widget.filter.to;
  bool _invalid = false;

  /// Rebuilds the date fields on Reset, with any text that is not a date.
  int _resets = 0;

  @override
  void dispose() {
    _actor.dispose();
    _action.dispose();
    _module.dispose();
    _objectType.dispose();
    _objectId.dispose();
    _caseId.dispose();
    super.dispose();
  }

  ActionLogFilter get _draft => ActionLogFilter(
    actorId: _actor.text.trim(),
    action: _action.text.trim(),
    module: _module.text.trim(),
    objectType: _objectType.text.trim(),
    objectId: _objectId.text.trim(),
    caseId: _caseId.text.trim(),
    emergencyOnly: _emergency,
    from: _dayStart(_from),
    to: _dayEnd(_to),
  );

  static DateTime? _dayStart(DateTime? day) =>
      day == null ? null : DateUtils.dateOnly(day);

  static DateTime? _dayEnd(DateTime? day) => day == null
      ? null
      : DateUtils.dateOnly(day)
            .add(const Duration(days: 1))
            .subtract(const Duration(milliseconds: 1));

  bool get _rangeError {
    final from = _draft.from;
    final to = _draft.to;
    return from != null && to != null && to.isBefore(from);
  }

  void _apply() {
    final draft = _draft;
    final bad =
        !LogFilterRules.isUuidOrEmpty(draft.actorId) ||
        !LogFilterRules.isUuidOrEmpty(draft.objectId) ||
        !LogFilterRules.isUuidOrEmpty(draft.caseId) ||
        _rangeError;
    setState(() => _invalid = bad);
    if (!bad) widget.onApply(draft);
  }

  void _reset() {
    for (final controller in [
      _actor,
      _action,
      _module,
      _objectType,
      _objectId,
      _caseId,
    ]) {
      controller.clear();
    }
    setState(() {
      _emergency = false;
      _resets++;
      _from = null;
      _to = null;
      _invalid = false;
    });
    widget.onApply(ActionLogFilter.none);
  }

  String? _idError(TextEditingController controller) =>
      _invalid && !LogFilterRules.isUuidOrEmpty(controller.text)
      ? context.l10n.complianceFilterIdError
      : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinDesktopFilterPanel(
      title: l10n.complianceFiltersTitle,
      subtitle: l10n.actionLogFiltersSubtitle,
      resetLabel: l10n.complianceFilterReset,
      onReset: _reset,
      applyLabel: l10n.complianceFilterApply,
      onApply: _apply,
      onClose: widget.onClose,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinCheckbox(
            selection: _emergency
                ? KezinCheckboxSelection.checked
                : KezinCheckboxSelection.unchecked,
            label: l10n.actionLogFilterEmergency,
            description: l10n.actionLogFilterEmergencyDescription,
            onChanged: (value) => setState(() => _emergency = value),
          ),
          KezinTextField(
            label: l10n.actionLogFilterActor,
            controller: _actor,
            helperText: l10n.complianceFilterIdHelper,
            errorText: _idError(_actor),
          ),
          KezinTextField(
            label: l10n.actionLogFilterAction,
            controller: _action,
            helperText: l10n.actionLogFilterActionHelper,
          ),
          KezinTextField(
            label: l10n.actionLogFilterModule,
            controller: _module,
          ),
          KezinTextField(
            label: l10n.actionLogFilterObjectType,
            controller: _objectType,
          ),
          KezinTextField(
            label: l10n.actionLogFilterObjectId,
            controller: _objectId,
            helperText: l10n.complianceFilterIdHelper,
            errorText: _idError(_objectId),
          ),
          KezinTextField(
            label: l10n.actionLogFilterCase,
            controller: _caseId,
            helperText: l10n.complianceFilterIdHelper,
            errorText: _idError(_caseId),
          ),
          LogDateRangeFields(
            key: ValueKey(_resets),
            from: _from,
            to: _to,
            rangeError: _invalid && _rangeError,
            onFromChanged: (value) => setState(() => _from = value),
            onToChanged: (value) => setState(() => _to = value),
          ),
        ],
      ),
    );
  }
}
