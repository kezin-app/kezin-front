import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/ui/common/internal/kezin_product_fallback_width.dart';
import 'package:shared/src/ui/common/places/internal/kezin_location_picker_layout.dart';
import 'package:shared/src/ui/common/places/kezin_location_picker_status.dart';
import 'package:shared/src/ui/common/places/kezin_location_picker_target.dart';

/// `Product/Desktop/LocationPicker`: the dialog panel that picks the Event
/// Location or the Meeting Point on desktop (BRQ-04 S7, R6; BRQ-14 S3).
///
/// `Surface`, Corner/Extra-large, padding 24, column gap 24: header
/// ([title] `headline/small`, Close), the optional target chips, the
/// search column (320: [search], then [results] or the chosen place) beside
/// the [map] or the `Shared/StateView` Error (gap 24; one over the other
/// below 600), and the actions side by side in equal halves (gap 12):
/// `Button/Outlined` Medium [cancelLabel] and `Button/Primary` Medium
/// [confirmLabel]. With a height bound the middle scrolls between the fixed
/// header and actions. Without a width bound it takes the Figma 960.
///
/// The screen opens it above the page (a dialog route, decision L6); it
/// is the dialog surface itself, so no other card wraps it.
class KezinDesktopLocationPicker extends StatelessWidget {
  const KezinDesktopLocationPicker({
    required this.title,
    required this.target,
    required this.status,
    required this.search,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.onConfirm,
    this.visitLabel,
    this.meetLabel,
    this.onTargetChanged,
    this.results,
    this.selectedLabel,
    this.selectedName,
    this.selectedAddress,
    this.map,
    this.errorTitle,
    this.errorMessage,
    this.retryLabel,
    this.onRetry,
    this.retrying = false,
    super.key,
  }) : assert(title != '', 'The picker needs a title'),
       assert(
         cancelLabel != '' && confirmLabel != '',
         'Cancel and Choose need labels: Cancel and Close are the way out',
       ),
       assert(
         onTargetChanged == null ||
             ((visitLabel ?? '') != '' && (meetLabel ?? '') != ''),
         'The target chips need visitLabel and meetLabel',
       ),
       assert(
         status != KezinLocationPickerStatus.selected ||
             (selectedName ?? '') != '',
         'Selected needs a selectedName',
       ),
       assert(
         status != KezinLocationPickerStatus.error ||
             ((errorTitle ?? '') != '' && (errorMessage ?? '') != ''),
         'Error needs errorTitle and errorMessage',
       );

  /// For example «Выбрать место».
  final String title;
  final KezinLocationPickerTarget target;
  final KezinLocationPickerStatus status;

  /// The screen's place search for a typed query: an editable
  /// `KezinCombobox` («Название или адрес») whose menu is the overlay of the
  /// matching catalog places and geocoded addresses, loading, empty and
  /// failure (decision L4). Shown in every status. Kezin geocodes nothing
  /// here.
  final Widget search;

  /// «Отмена»; Cancel and Close both call [onCancel].
  final String cancelLabel;
  final VoidCallback onCancel;

  /// «Выбрать это место» (BRQ-04 S7 step 4); enabled only in Selected with
  /// [onConfirm].
  final String confirmLabel;
  final VoidCallback? onConfirm;

  /// «Место активности» / «Точка сбора»: with [onTargetChanged] the two
  /// target chips show and switch the target (decision L5).
  final String? visitLabel;
  final String? meetLabel;
  final ValueChanged<KezinLocationPickerTarget>? onTargetChanged;

  /// Search, before a query: the list under the field for browsing, for
  /// example the popular catalog places as `KezinLocationCard`s grouped
  /// «Природа» / «Заведения» (BRQ-04 S7 step 1). Typed-query results go to
  /// the [search] overlay, not here; null shows no list.
  final Widget? results;

  /// Selected: «Выбранное место» (optional), the place [selectedName] and
  /// its [selectedAddress] (optional); announced as a live region. Empty
  /// texts hide like null (an empty name hides the block in release).
  final String? selectedLabel;
  final String? selectedName;
  final String? selectedAddress;

  /// Search and Selected: the screen's `KezinMapPreview` with its markers
  /// (the OpenStreetMap layer and the attribution are the preview's);
  /// null shows nothing.
  final Widget? map;

  /// Error: `Shared/StateView` Error texts (a live region) and the optional
  /// Retry; both texts empty hide it in release.
  final String? errorTitle;
  final String? errorMessage;
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// Error: Retry is running; its button shows its loading state and
  /// ignores taps while the error stays.
  final bool retrying;

  @override
  Widget build(BuildContext context) => KezinProductFallbackWidth(
    width: KezinSize.locationPickerDesktopWidth,
    child: Material(
      color: context.kezinColors.surface,
      shape: KezinShape.shapeExtraLarge,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        child: KezinLocationPickerLayout(
          desktop: true,
          title: title,
          target: target,
          status: status,
          search: search,
          cancelLabel: cancelLabel,
          onCancel: onCancel,
          confirmLabel: confirmLabel,
          onConfirm: onConfirm,
          visitLabel: visitLabel,
          meetLabel: meetLabel,
          onTargetChanged: onTargetChanged,
          results: results,
          selectedLabel: selectedLabel,
          selectedName: selectedName,
          selectedAddress: selectedAddress,
          map: map,
          errorTitle: errorTitle,
          errorMessage: errorMessage,
          retryLabel: retryLabel,
          onRetry: onRetry,
          retrying: retrying,
        ),
      ),
    ),
  );
}
