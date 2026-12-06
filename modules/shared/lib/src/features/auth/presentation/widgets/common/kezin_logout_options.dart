import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';

/// Which sign-out of `Product/Shared/LogoutOptions` is running.
enum KezinLogoutScope { thisDevice, allDevices }

/// `Product/Shared/LogoutOptions`: the sign-out choices of Profile → «Выйти»
/// (PRD FR-010; BRQ-10 N13 "sign-out elsewhere").
///
/// Content only: the screen puts it into `KezinBottomSheet` (title «Выйти
/// из аккаунта?») or `KezinDialog`. Column gap 16: two option rows (gap 4;
/// glyph, label, description; at least 56 high) — [thisDeviceLabel]
/// (`Person`) and [allDevicesLabel] (`Close`, in `Error`: it signs out
/// everywhere) — then the full-width `Button/Secondary` [cancelLabel].
/// The consequences are in the descriptions; every text is the screen's.
/// [signingOut] shows the tapped option loading and disables the other
/// option and Cancel until the screen closes the sheet.
/// Without a width bound it takes the Figma 408.
class KezinLogoutOptions extends StatelessWidget {
  const KezinLogoutOptions({
    required this.thisDeviceLabel,
    required this.onThisDevice,
    required this.allDevicesLabel,
    required this.onAllDevices,
    required this.cancelLabel,
    required this.onCancel,
    this.thisDeviceDescription,
    this.allDevicesDescription,
    this.signingOut,
    super.key,
  });

  /// «Только на этом устройстве».
  final String thisDeviceLabel;

  /// «На других устройствах вход сохранится».
  final String? thisDeviceDescription;
  final VoidCallback onThisDevice;

  /// «На всех устройствах».
  final String allDevicesLabel;

  /// «Понадобится войти заново везде».
  final String? allDevicesDescription;
  final VoidCallback onAllDevices;

  /// «Отмена».
  final String cancelLabel;
  final VoidCallback onCancel;

  /// The sign-out in progress, or null.
  final KezinLogoutScope? signingOut;

  @override
  Widget build(BuildContext context) {
    return KezinProductFallbackWidth(
      width: KezinSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: KezinSpacing.spacing4,
            children: [
              KezinSettingsRow(
                title: thisDeviceLabel,
                description: thisDeviceDescription,
                leadingIcon: KezinIcons.person,
                accessory: KezinSettingsAccessory.none,
                loading: signingOut == KezinLogoutScope.thisDevice,
                enabled: signingOut != KezinLogoutScope.allDevices,
                onTap: onThisDevice,
              ),
              KezinSettingsRow(
                title: allDevicesLabel,
                description: allDevicesDescription,
                leadingIcon: KezinIcons.close,
                accessory: KezinSettingsAccessory.none,
                tone: KezinActionTone.destructive,
                loading: signingOut == KezinLogoutScope.allDevices,
                enabled: signingOut != KezinLogoutScope.thisDevice,
                onTap: onAllDevices,
              ),
            ],
          ),
          KezinButton(
            label: cancelLabel,
            onPressed: signingOut == null ? onCancel : null,
            type: KezinButtonType.secondary,
          ),
        ],
      ),
    );
  }
}
