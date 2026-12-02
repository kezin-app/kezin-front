import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The optional expiry date and use limit of the link (BRQ-07 S3 step 2,
/// R11). Cleared fields mean "no limit"; the use limit field reads 0 for
/// none.
class PrivateLinkLimitsForm extends StatefulWidget {
  const PrivateLinkLimitsForm({
    required this.link,
    required this.saving,
    required this.onSave,
    super.key,
  });

  final PrivateLink link;
  final bool saving;
  final ValueChanged<PrivateLinkLimits> onSave;

  @override
  State<PrivateLinkLimitsForm> createState() => _PrivateLinkLimitsFormState();
}

class _PrivateLinkLimitsFormState extends State<PrivateLinkLimitsForm> {
  late DateTime? _expiresOn = switch (widget.link.expiresAt) {
    final at? => almatyWallTime(at),
    null => null,
  };
  late int _maxUses = widget.link.maxUses ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = almatyWallTime(DateTime.now());
    final first = DateTime(today.year, today.month, today.day);
    final last = almatyWallTime(widget.link.validUntil);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        KezinDateField(
          label: l10n.privateLinkExpiryLabel,
          value: _expiresOn,
          firstDate: first,
          lastDate: DateTime(last.year, last.month, last.day),
          confirmLabel: l10n.privateLinkPickerConfirm,
          helperText: l10n.privateLinkExpiryHelper,
          clearable: true,
          useRootNavigator: true,
          onChanged: (date) => setState(() => _expiresOn = date),
        ),
        KezinNumberField(
          label: l10n.privateLinkMaxUsesLabel,
          value: _maxUses,
          max: 10000,
          helperText: l10n.privateLinkMaxUsesHelper,
          onChanged: (value) => setState(() => _maxUses = value),
        ),
        KezinButton(
          label: l10n.privateLinkSaveLimits,
          type: KezinButtonType.secondary,
          loading: widget.saving,
          onPressed: () {
            final date = _expiresOn;
            widget.onSave(
              PrivateLinkLimits(
                // The link expires at the end of the chosen Almaty day.
                expiresAt: date == null
                    ? null
                    : fromAlmatyWall(
                        DateTime(date.year, date.month, date.day, 23, 59),
                      ),
                maxUses: _maxUses == 0 ? null : _maxUses,
              ),
            );
          },
        ),
      ],
    );
  }
}
