import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_actions.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_column.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_panel_header.dart';
import 'package:shared/src/common/presentation/widgets/kezin_filter_option.dart';
import 'package:shared/src/features/places/presentation/widgets/common/kezin_location_picker_status.dart';
import 'package:shared/src/features/places/presentation/widgets/common/kezin_location_picker_target.dart';

/// The body shared by `KezinMobileLocationPicker` and
/// `KezinDesktopLocationPicker`: header, target chips, the search column
/// (field, results or the selected place), the map or the error, and the
/// Cancel / Choose actions, all in a column of gap 24. [desktop] lays the
/// search column (`KezinSize.locationPickerSearchWidth`) beside the map
/// (gap 24) from `KezinSize.locationPickerSideBySideMin`, so the map is at
/// least as wide as the column, puts the actions side by side and uses a
/// `headline/small` title. An empty selected name or empty error texts
/// hide their block (release fallback of the public asserts).
class KezinLocationPickerLayout extends StatelessWidget {
  const KezinLocationPickerLayout({
    required this.desktop,
    required this.title,
    required this.target,
    required this.status,
    required this.search,
    required this.cancelLabel,
    required this.onCancel,
    required this.confirmLabel,
    required this.onConfirm,
    required this.visitLabel,
    required this.meetLabel,
    required this.onTargetChanged,
    required this.results,
    required this.selectedLabel,
    required this.selectedName,
    required this.selectedAddress,
    required this.map,
    required this.errorTitle,
    required this.errorMessage,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final bool desktop;
  final String title;
  final KezinLocationPickerTarget target;
  final KezinLocationPickerStatus status;
  final Widget search;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String confirmLabel;
  final VoidCallback? onConfirm;
  final String? visitLabel;
  final String? meetLabel;
  final ValueChanged<KezinLocationPickerTarget>? onTargetChanged;
  final Widget? results;
  final String? selectedLabel;
  final String? selectedName;
  final String? selectedAddress;
  final Widget? map;
  final String? errorTitle;
  final String? errorMessage;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = context.kezinText;
    final onTargetChanged = this.onTargetChanged;
    final visitLabel = this.visitLabel ?? '';
    final meetLabel = this.meetLabel ?? '';
    final searchColumn = _SearchColumn(layout: this);
    final mapOrError = _MapOrError(layout: this);
    return KezinPanelColumn(
      gap: KezinSpacing.spacing24,
      header: [
        KezinPanelHeader(
          title: title,
          titleStyle: desktop ? text.headlineSmall : text.titleLarge,
          onClose: onCancel,
        ),
        if (onTargetChanged != null &&
            visitLabel.isNotEmpty &&
            meetLabel.isNotEmpty)
          _TargetChips(
            target: target,
            visitLabel: visitLabel,
            meetLabel: meetLabel,
            onChanged: onTargetChanged,
          ),
      ],
      body: desktop
          ? _SideBySide(start: searchColumn, end: mapOrError)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing24,
              children: [searchColumn, mapOrError],
            ),
      footer: KezinPanelActions(
        secondaryLabel: cancelLabel,
        onSecondary: onCancel,
        primaryLabel: confirmLabel,
        onPrimary: status == KezinLocationPickerStatus.selected
            ? onConfirm
            : null,
        stacked: !desktop,
        gap: KezinSpacing.spacing12,
      ),
    );
  }
}

/// «Место активности» / «Точка сбора» as `Shared/Chip/Choice`s (Figma
/// draws filter chips): one is always selected, a tap on the other switches
/// the target, a repeated tap does nothing; announced as one group named
/// by both labels.
class _TargetChips extends StatelessWidget {
  const _TargetChips({
    required this.target,
    required this.visitLabel,
    required this.meetLabel,
    required this.onChanged,
  });

  final KezinLocationPickerTarget target;
  final String visitLabel;
  final String meetLabel;
  final ValueChanged<KezinLocationPickerTarget> onChanged;

  @override
  Widget build(BuildContext context) => KezinChoiceChipWrap(
    semanticLabel: '$visitLabel / $meetLabel',
    options: [
      KezinFilterOption(
        id: KezinLocationPickerTarget.visit.name,
        label: visitLabel,
      ),
      KezinFilterOption(
        id: KezinLocationPickerTarget.meet.name,
        label: meetLabel,
      ),
    ],
    selectedId: target.name,
    onSelected: (id) => onChanged(KezinLocationPickerTarget.values.byName(id)),
  );
}

/// The search field, then (Search) the caller's results or (Selected) the
/// chosen place; gap 16.
class _SearchColumn extends StatelessWidget {
  const _SearchColumn({required this.layout});

  final KezinLocationPickerLayout layout;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final results = layout.results;
    final selectedLabel = layout.selectedLabel;
    final selectedName = layout.selectedName ?? '';
    final selectedAddress = layout.selectedAddress;
    final selected =
        layout.status == KezinLocationPickerStatus.selected &&
        selectedName.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: KezinSpacing.spacing16,
      children: [
        layout.search,
        if (layout.status == KezinLocationPickerStatus.search &&
            results != null)
          results,
        if (selected)
          Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing16,
              children: [
                if (selectedLabel != null && selectedLabel.isNotEmpty)
                  Text(
                    selectedLabel,
                    style: text.labelLarge?.copyWith(color: scheme.onSurface),
                  ),
                Text(
                  selectedName,
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                if (selectedAddress != null && selectedAddress.isNotEmpty)
                  Text(
                    selectedAddress,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The caller's map (Search, Selected) or `Shared/StateView` Error with
/// Retry (Error), whose texts are a live region.
class _MapOrError extends StatelessWidget {
  const _MapOrError({required this.layout});

  final KezinLocationPickerLayout layout;

  @override
  Widget build(BuildContext context) {
    if (layout.status != KezinLocationPickerStatus.error) {
      return layout.map ?? const SizedBox.shrink();
    }
    final title = layout.errorTitle ?? '';
    final message = layout.errorMessage ?? '';
    if (title.isEmpty && message.isEmpty) return const SizedBox.shrink();
    final retryLabel = layout.retryLabel;
    final onRetry = layout.onRetry;
    final hasRetry =
        retryLabel != null && retryLabel.isNotEmpty && onRetry != null;
    return Semantics(
      container: true,
      liveRegion: true,
      child: KezinStateView(
        type: KezinStateViewType.error,
        title: title,
        description: message,
        actionLabel: hasRetry ? retryLabel : null,
        onAction: hasRetry ? onRetry : null,
      ),
    );
  }
}

/// Desktop: [start] (the search column) beside [end] (gap 24) from
/// `KezinSize.locationPickerSideBySideMin`, otherwise one over the other.
class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth >= KezinSize.locationPickerSideBySideMin
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing24,
            children: [
              SizedBox(
                width: KezinSize.locationPickerSearchWidth,
                child: start,
              ),
              Expanded(child: end),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: KezinSpacing.spacing24,
            children: [start, end],
          ),
  );
}
