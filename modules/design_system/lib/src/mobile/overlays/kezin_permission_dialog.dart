import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_dialog_frame.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_action_button.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_inherit.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_motion.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_scope.dart';
import 'package:design_system/src/common/overlays/kezin_overlay_action.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/PermissionDialog`: asks for a device permission (camera,
/// photos, location) in the centre of the window over a scrim — 320 wide
/// at most, `Surface Container High`, Corner/Extra-large, padding 24, a
/// 40 dp icon, centred title and description, then the Primary "allow"
/// and the Text "not now" buttons over the full width.
///
/// [KezinPermissionDialog.show] completes with true (allow), false (not
/// now) or null (scrim, Escape, back; `dismissible` false keeps it open
/// on those).
class KezinPermissionDialog extends StatelessWidget {
  const KezinPermissionDialog({
    required this.icon,
    required this.title,
    required this.description,
    required this.allowLabel,
    required this.notNowLabel,
    super.key,
  });

  /// Figma `Icon`.
  final KezinIcons icon;

  /// Figma `Title`.
  final String title;

  /// Figma `Description`: why the app needs the permission.
  final String description;

  /// Label of the Primary button ("Allow").
  final String allowLabel;

  /// Label of the Text button ("Not now").
  final String notNowLabel;

  /// Opens the dialog; see [KezinPermissionDialog].
  static Future<bool?> show(
    BuildContext context, {
    required KezinIcons icon,
    required String title,
    required String description,
    required String allowLabel,
    required String notNowLabel,
    bool dismissible = true,
    bool useRootNavigator = true,
  }) {
    final opener = context;
    return showDialog<bool>(
      context: context,
      barrierDismissible: dismissible,
      useRootNavigator: useRootNavigator,
      animationStyle: KezinOverlayMotion.style(context),
      builder: (context) => KezinOverlayInherit(
        opener: opener,
        child: PopScope(
          canPop: dismissible,
          child: KezinDialogFrame(
            minWidth: KezinSize.dialogMinWidth,
            maxWidth: KezinSize.permissionDialogWidth,
            child: KezinPermissionDialog(
              icon: icon,
              title: title,
              description: description,
              allowLabel: allowLabel,
              notNowLabel: notNowLabel,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return KezinOverlayClaim(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Material(
          color: scheme.surfaceContainerHigh,
          shape: KezinShape.shapeExtraLarge,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: KezinSpacing.spacing16,
                      children: [
                        KezinIcon(
                          icon,
                          size: KezinSize.permissionDialogIcon,
                          color: scheme.onSurface,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: KezinSpacing.spacing8,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: text.headlineSmall?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              description,
                              textAlign: TextAlign.center,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KezinSpacing.spacing8,
                  children: [
                    KezinOverlayActionButton<bool>(
                      action: KezinOverlayAction(
                        label: allowLabel,
                        value: true,
                      ),
                      type: KezinButtonType.primary,
                    ),
                    KezinOverlayActionButton<bool>(
                      action: KezinOverlayAction(
                        label: notNowLabel,
                        value: false,
                      ),
                      type: KezinButtonType.text,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
