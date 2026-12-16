import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The camera is off for the app (BRQ-06 A4): why it is needed, the link to
/// the settings and the other way to be marked present.
class ScannerPermissionDenied extends StatelessWidget {
  const ScannerPermissionDenied({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAnswerPage(
      status: KezinAnswerPageStatus.error,
      illustration: StatusIllustration.error,
      title: l10n.scannerPermissionTitle,
      description: l10n.scannerPermissionDescription,
      primaryActionLabel: l10n.scannerOpenSettings,
      onPrimaryAction: () => unawaited(AppSettings.openAppSettings()),
      secondaryActionLabel: l10n.scannerBack,
      onSecondaryAction: onBack,
    );
  }
}
