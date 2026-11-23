import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/OTP/Resend`.
enum KezinOtpResendStatus {
  /// Waiting for the next allowed send; the button is disabled and shows
  /// the remaining time.
  cooldown,

  /// The code can be sent again.
  ready,

  /// The request is running; the button shows its spinner.
  sending,

  /// The last send failed; the message shows above the button.
  error,
}

/// `Shared/OTP/Resend`: a Medium Text button to send the code again, at the
/// start of a row that fills its parent.
///
/// Taps reach [onPressed] only in [KezinOtpResendStatus.ready] and
/// [KezinOtpResendStatus.error]. The countdown, throttling and expiry belong
/// to the caller, which formats [cooldownLabel].
class KezinOtpResend extends StatelessWidget {
  const KezinOtpResend({
    required this.status,
    required this.label,
    required this.cooldownLabel,
    required this.onPressed,
    this.errorText,
    super.key,
  }) : assert(
         status != KezinOtpResendStatus.error ||
             (errorText != null && errorText != ''),
         'The error status needs its message',
       );

  final KezinOtpResendStatus status;

  /// Button label when the code can be sent, for example «Send again».
  final String label;

  /// Button label during the cooldown, for example «Resend in 00:30».
  final String cooldownLabel;

  final VoidCallback? onPressed;

  /// Figma `Error Message`, shown in [KezinOtpResendStatus.error].
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    final tappable =
        status == KezinOtpResendStatus.ready ||
        status == KezinOtpResendStatus.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      // The text-entry root gap; Figma stacks them with no gap, so the
      // message touched the button frame.
      spacing: KezinSpacing.spacing8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status == KezinOtpResendStatus.error && errorText != null)
          Semantics(
            liveRegion: true,
            child: Text(
              errorText,
              style: context.kezinText.bodySmall?.copyWith(
                color: context.kezinColors.error,
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: KezinButton(
            type: KezinButtonType.text,
            // Figma `Shared/OTP/Resend` hugs its label.
            expand: false,
            label: status == KezinOtpResendStatus.cooldown
                ? cooldownLabel
                : label,
            loading: status == KezinOtpResendStatus.sending,
            onPressed: tappable || status == KezinOtpResendStatus.sending
                ? onPressed
                : null,
          ),
        ),
      ],
    );
  }
}
