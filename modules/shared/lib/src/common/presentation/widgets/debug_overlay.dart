import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:inspector/inspector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

class DebugOverlay extends StatelessWidget {
  const DebugOverlay({
    required this.showTalkerDock,
    required this.onOpenTalker,
    required this.child,
    required this.bannerColor,
    required this.environment,
    this.debugMode = kDebugMode,
    super.key,
  });

  final ValueNotifier<bool> showTalkerDock;
  final VoidCallback onOpenTalker;
  final Widget child;
  final Color bannerColor;
  final String environment;
  final bool debugMode;

  @override
  Widget build(BuildContext context) {
    final isDevelopment = environment.trim().toLowerCase() == 'development';
    if (!isDevelopment && !debugMode) {
      return child;
    }

    return Stack(
      children: [
        // inspector still builds on the in-framework Material library.
        // ignore: deprecated_member_use, temporary bridge until inspector migrates to material_ui.
        MaterialUiCompatibilityBridge(
          child: Inspector(isEnabled: true, child: child),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: showTalkerDock,
          builder: (context, showTalkerDock, _) {
            if (!showTalkerDock) return const SizedBox.shrink();

            return PositionedDirectional(
              bottom: KezinSpacing.spacing20,
              end: KezinSpacing.spacing20,
              child: KezinButton(
                label: context.l10n.debugTalkerOpen,
                onPressed: onOpenTalker,
                size: KezinButtonSize.small,
                expand: false,
              ),
            );
          },
        ),
        Align(
          alignment: Alignment.topRight,
          child: Banner(
            message: environment,
            location: BannerLocation.topEnd,
            color: bannerColor,
          ),
        ),
      ],
    );
  }
}
