import 'dart:async';

import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared/ui_mobile.dart';

/// The camera behind the viewfinder (BRQ-06 S1 step 2). It reads QR codes
/// only and reports the first value of each read to [onCode]; [checking]
/// shows the progress in the viewfinder while a read code is sent. A denied
/// camera is shown by [permissionDeniedBuilder] (A4).
class ScannerCamera extends StatefulWidget {
  const ScannerCamera({
    required this.onCode,
    required this.checking,
    required this.permissionDeniedBuilder,
    super.key,
  });

  final ValueChanged<String> onCode;
  final bool checking;
  final WidgetBuilder permissionDeniedBuilder;

  @override
  State<ScannerCamera> createState() => _ScannerCameraState();
}

class _ScannerCameraState extends State<ScannerCamera> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onCode(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<MobileScannerState>(
        valueListenable: _controller,
        builder: (context, camera, _) =>
            camera.error?.errorCode == MobileScannerErrorCode.permissionDenied
            ? widget.permissionDeniedBuilder(context)
            : KezinQrScannerFrame(
                state: widget.checking
                    ? KezinQrScannerState.checking
                    : KezinQrScannerState.scanning,
                hint: widget.checking
                    ? context.l10n.scannerChecking
                    : context.l10n.scannerHint,
                preview: MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) =>
                      ColoredBox(color: context.kezinColors.scrim),
                ),
              ),
      );
}
