import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/common/presentation/helpers/almaty_time.dart';
import 'package:client_attendance/src/features/event_qr/domain/entities/event_qr_view.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The code, its counter and the explanation of its window (BRQ-06 S1 steps 1
/// and 3, R2). Outside the window the code is drawn inactive and the window
/// is explained.
class EventQrContent extends StatelessWidget {
  const EventQrContent({required this.view, super.key});

  final EventQrView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = view.code;
    final summary = view.summary;
    final active = code.state == EventQrState.active;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing24,
        children: [
          EventQrCode(
            data: code.token,
            state: active ? QrCodeState.active : QrCodeState.inactive,
          ),
          if (summary != null)
            AttendanceSummary(
              title: l10n.eventQrMarked(
                summary.markedCount,
                summary.totalCount,
              ),
              hint: active
                  ? l10n.eventQrHint
                  : switch (code.state) {
                      EventQrState.notYetValid => l10n.eventQrNotYetValid,
                      _ => l10n.eventQrExpired,
                    },
            )
          else
            AttendanceSummary(title: l10n.eventQrHint),
          _WindowText(code: code),
        ],
      ),
    );
  }
}

class _WindowText extends StatelessWidget {
  const _WindowText({required this.code});

  final EventCheckInCode code;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.eventQrWindow(
      almatyTime(code.validFrom),
      almatyTime(code.validTo),
    ),
    textAlign: TextAlign.center,
    style: context.dsText.bodyMedium?.copyWith(
      color: context.dsColors.onSurfaceVariant,
    ),
  );
}
