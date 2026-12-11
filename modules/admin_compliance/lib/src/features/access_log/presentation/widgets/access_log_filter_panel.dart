import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/widgets/log_date_range_fields.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:admin_compliance/src/features/access_log/presentation/extensions/access_kind_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The filter panel of the access log (BRQ-13 R7): actor, kind, object and a
/// time range. Choices are kept as a draft and reach the log only on Apply,
/// when an identifier that is not a UUID or a range that ends before it
/// starts is refused.
class AccessLogFilterPanel extends StatefulWidget {
  const AccessLogFilterPanel({
    required this.filter,
    required this.onApply,
    required this.onClose,
    super.key,
  });

  /// The filters now applied.
  final AccessLogFilter filter;
  final ValueChanged<AccessLogFilter> onApply;
  final VoidCallback onClose;

  @override
  State<AccessLogFilterPanel> createState() => _AccessLogFilterPanelState();
}

class _AccessLogFilterPanelState extends State<AccessLogFilterPanel> {
  late final _actor = TextEditingController(text: widget.filter.actorId);
  late final _objectType = TextEditingController(
    text: widget.filter.objectType,
  );
  late final _objectId = TextEditingController(text: widget.filter.objectId);
  late AccessKind? _kind = widget.filter.kind;
  late DateTime? _from = widget.filter.from;
  late DateTime? _to = widget.filter.to;
  bool _invalid = false;

  /// Rebuilds the date fields on Reset, with any text that is not a date.
  int _resets = 0;

  @override
  void dispose() {
    _actor.dispose();
    _objectType.dispose();
    _objectId.dispose();
    super.dispose();
  }

  AccessLogFilter get _draft => AccessLogFilter(
    actorId: _actor.text.trim(),
    objectType: _objectType.text.trim(),
    objectId: _objectId.text.trim(),
    kind: _kind,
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
        _rangeError;
    setState(() => _invalid = bad);
    if (!bad) widget.onApply(draft);
  }

  void _reset() {
    _actor.clear();
    _objectType.clear();
    _objectId.clear();
    setState(() {
      _kind = null;
      _resets++;
      _from = null;
      _to = null;
      _invalid = false;
    });
    widget.onApply(AccessLogFilter.none);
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
      subtitle: l10n.accessLogFiltersSubtitle,
      resetLabel: l10n.complianceFilterReset,
      onReset: _reset,
      applyLabel: l10n.complianceFilterApply,
      onApply: _apply,
      onClose: widget.onClose,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinTextField(
            label: l10n.actionLogFilterActor,
            controller: _actor,
            helperText: l10n.complianceFilterIdHelper,
            errorText: _idError(_actor),
          ),
          KezinSelectField<AccessKind>(
            label: l10n.accessLogFilterKind,
            placeholder: l10n.incidentsFilterAll,
            value: _kind,
            clearable: true,
            options: [
              for (final kind in AccessKind.values)
                if (kind != AccessKind.unknown)
                  KezinSelectOption(value: kind, label: kind.label(l10n)),
            ],
            onChanged: (value) => setState(() => _kind = value),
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
