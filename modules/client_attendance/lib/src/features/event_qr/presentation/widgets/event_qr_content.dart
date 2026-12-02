import 'package:client_attendance/src/common/domain/entities/event_qr_code.dart';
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
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            KezinEventQrCode(
              data: code.token,
              state: active
                  ? KezinQrCodeState.active
                  : KezinQrCodeState.inactive,
            ),
            if (summary != null)
              KezinAttendanceSummary(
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
              KezinAttendanceSummary(title: l10n.eventQrHint),
            _WindowText(code: code),
          ],
        ),
      ),
    );
  }
}

class _WindowText extends StatelessWidget {
  const _WindowText({required this.code});

  final EventQrCode code;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.eventQrWindow(
      almatyTime(code.validFrom),
      almatyTime(code.validTo),
    ),
    textAlign: TextAlign.center,
    style: context.kezinText.bodyMedium?.copyWith(
      color: context.kezinColors.onSurfaceVariant,
    ),
  );
}
