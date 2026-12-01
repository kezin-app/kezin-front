import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_interval_row.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_text_trio.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The dates on which the hours differ from the week: closed, or other
/// intervals, with a note (BRQ-13 S6 step 1).
class PlaceExceptionsEditor extends StatelessWidget {
  const PlaceExceptionsEditor({
    required this.controller,
    required this.availability,
    super.key,
    this.errorText,
  });

  final PlaceFormController controller;
  final KezinFieldAvailability availability;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final error = errorText;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.placeFormExceptionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          Text(
            l10n.placeFormExceptionsTitle,
            style: text.titleSmall?.copyWith(color: scheme.onSurface),
          ),
          Text(
            l10n.placeFormExceptionsHelper,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          for (final exception in controller.exceptions)
            PlaceExceptionRow(
              key: ObjectKey(exception),
              exception: exception,
              availability: availability,
              onChanged: controller.changed,
              onRemove: () => controller.removeException(exception),
            ),
          if (error != null)
            Text(
              error,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
          if (availability == KezinFieldAvailability.enabled)
            KezinButton(
              label: l10n.placeFormAddException,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: controller.addException,
            ),
        ],
      ),
    );
  }
}

/// One exceptional date: the date, closed or open at other times, the
/// intervals and a note in three languages.
class PlaceExceptionRow extends StatelessWidget {
  const PlaceExceptionRow({
    required this.exception,
    required this.availability,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final PlaceExceptionEdit exception;
  final KezinFieldAvailability availability;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final date = exception.date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: KezinSpacing.spacing12,
          children: [
            SizedBox(
              width: 240,
              child: KezinDateField(
                label: l10n.placeFormExceptionDate,
                value: date,
                firstDate: DateTime(now.year - 1),
                lastDate: DateTime(now.year + 3),
                confirmLabel: l10n.placeFormPickerConfirm,
                availability: availability,
                onChanged: (value) {
                  exception.date = value;
                  onChanged();
                },
              ),
            ),
            SizedBox(
              width: 240,
              child: KezinCheckbox(
                label: l10n.placeFormExceptionClosed,
                selection: exception.isClosed
                    ? KezinCheckboxSelection.checked
                    : KezinCheckboxSelection.unchecked,
                availability: availability,
                onChanged: (closed) {
                  exception.isClosed = closed;
                  if (!closed && exception.intervals.isEmpty) {
                    exception.intervals = [const PlaceIntervalEdit()];
                  }
                  onChanged();
                },
              ),
            ),
            if (availability == KezinFieldAvailability.enabled)
              KezinIconButton(
                icon: KezinIcons.trash,
                semanticLabel: l10n.placeFormRemoveException,
                type: KezinButtonType.text,
                size: KezinButtonSize.small,
                onPressed: onRemove,
              ),
          ],
        ),
        if (!exception.isClosed) ...[
          for (var i = 0; i < exception.intervals.length; i++)
            PlaceIntervalRow(
              interval: exception.intervals[i],
              label: l10n.placeFormExceptionDate,
              availability: availability,
              onChanged: (value) {
                exception.intervals = [...exception.intervals]..[i] = value;
                onChanged();
              },
              onRemove: () {
                exception.intervals = [...exception.intervals]..removeAt(i);
                onChanged();
              },
            ),
          if (availability == KezinFieldAvailability.enabled)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: l10n.placeFormAddInterval,
                type: KezinButtonType.text,
                size: KezinButtonSize.small,
                expand: false,
                onPressed: () {
                  exception.intervals = [
                    ...exception.intervals,
                    const PlaceIntervalEdit(),
                  ];
                  onChanged();
                },
              ),
            ),
        ],
        PlaceTextTrio(
          label: l10n.placeFormExceptionNote,
          controllers: exception.note,
          maxLength: 2000,
          availability: availability,
        ),
      ],
    );
  }
}
