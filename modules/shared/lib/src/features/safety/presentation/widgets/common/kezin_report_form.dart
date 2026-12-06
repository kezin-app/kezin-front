import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';
import 'package:shared/src/features/safety/presentation/widgets/common/kezin_report_reason.dart';

/// `Product/Shared/ReportForm` (`Step=Form`): the report on an event, a
/// person, a profile photo, a chat message or Kezin itself (BRQ-11 S1;
/// BRQ-09 S2). `Step=Sent` is `KezinReportSent`.
///
/// Content only (decision C1): the screen or sheet gives the surface,
/// padding and scrolling. Column gap 16: [title] (`headline/small`, a
/// header), [subject] (`body/medium`), [reasonsTitle] (`title/medium`),
/// one `Shared/Radio` per [reasons] (selected by [selectedReasonId]),
/// [reasonError] (`body/small`, `Error`; `Validation=Error`), with
/// [depictedLabel] the image-rights checkbox (BRQ-11 S5 step 1), the
/// `Shared/TextArea` [comment] (20–1 000 characters, the screen's limits
/// and messages), the optional screenshots text button, the checkboxes
/// «happened offline» (with the screen's [offlineDate] field while
/// ticked), «Kezin may contact me» and, with [blockLabel], «Also block»
/// (BRQ-09 A8), the [note] (`body/small`: the identity warning of BRQ-11
/// R4), the optional 112 hint ([emergencyTitle], BRQ-11 A5) as a Warning
/// banner, and the full-width `Button/Primary` [submitLabel] and
/// `Button/Outlined` [cancelLabel]. [submitting] (`Async=Submitting`)
/// shows the submit button loading and disables every other control of
/// the form, Cancel and the 112 action included. [comment] and
/// [offlineDate] are the screen's widgets: the screen disables them while
/// submitting. The 112 action shows only with its callback. Reason ids
/// must be unique and [selectedReasonId] one of them (asserted). The
/// screen keeps the values, counts and validates. Without a width bound
/// the form takes the Figma 560.
class KezinReportForm extends StatelessWidget {
  const KezinReportForm({
    required this.title,
    required this.reasonsTitle,
    required this.reasons,
    required this.selectedReasonId,
    required this.onReasonChanged,
    required this.comment,
    required this.offlineLabel,
    required this.offline,
    required this.onOfflineChanged,
    required this.contactLabel,
    required this.contact,
    required this.onContactChanged,
    required this.submitLabel,
    required this.onSubmit,
    required this.cancelLabel,
    required this.onCancel,
    this.subject,
    this.reasonError,
    this.screenshotsLabel,
    this.onAddScreenshots,
    this.offlineDescription,
    this.offlineDate,
    this.contactDescription,
    this.depictedLabel,
    this.depictedDescription,
    this.depicted = false,
    this.onDepictedChanged,
    this.blockLabel,
    this.blockDescription,
    this.block = false,
    this.onBlockChanged,
    this.note,
    this.emergencyTitle,
    this.emergencyActionLabel,
    this.onEmergencyAction,
    this.submitting = false,
    super.key,
  });

  /// «Пожаловаться».
  final String title;

  /// Figma `Subject`, for example «Встреча «На Көк-Жайлау вместе»».
  final String? subject;

  /// «Что произошло?».
  final String reasonsTitle;
  final List<KezinReportReason> reasons;
  final String? selectedReasonId;
  final ValueChanged<String> onReasonChanged;

  /// «Выберите причину обращения».
  final String? reasonError;

  /// The screen's `KezinTextArea` (label «Комментарий», counter, error).
  final Widget comment;

  /// «Добавить скриншоты · до 3»; hidden without [onAddScreenshots].
  final String? screenshotsLabel;
  final VoidCallback? onAddScreenshots;

  /// «Это случилось на встрече офлайн».
  final String offlineLabel;
  final String? offlineDescription;
  final bool offline;
  final ValueChanged<bool> onOfflineChanged;

  /// The screen's date field, shown while [offline] is ticked.
  final Widget? offlineDate;

  /// «Kezin может связаться со мной».
  final String contactLabel;
  final String? contactDescription;
  final bool contact;
  final ValueChanged<bool> onContactChanged;

  /// «Я человек на фото и возражаю против публикации» (BRQ-11 S5 step 1),
  /// asked under the image-rights reason; null hides it.
  final String? depictedLabel;
  final String? depictedDescription;
  final bool depicted;
  final ValueChanged<bool>? onDepictedChanged;

  /// «Также заблокировать пользователя» (Figma `Show Block`); null hides it.
  final String? blockLabel;
  final String? blockDescription;
  final bool block;
  final ValueChanged<bool>? onBlockChanged;

  /// For example «Не добавляйте лишние персональные данные.».
  final String? note;

  /// «Если вам угрожает опасность сейчас, звоните 112» (category R1).
  final String? emergencyTitle;

  /// «Позвонить 112».
  final String? emergencyActionLabel;
  final VoidCallback? onEmergencyAction;

  /// «Отправить жалобу».
  final String submitLabel;
  final VoidCallback? onSubmit;

  /// «Отмена».
  final String cancelLabel;
  final VoidCallback onCancel;

  /// Figma `Async=Submitting`.
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    assert(
      reasons.map((reason) => reason.id).toSet().length == reasons.length,
      'Reason ids must be unique',
    );
    assert(
      selectedReasonId == null ||
          reasons.any((reason) => reason.id == selectedReasonId),
      'selectedReasonId must be one of the reasons',
    );
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final subject = this.subject;
    final reasonError = this.reasonError;
    final screenshotsLabel = this.screenshotsLabel;
    final offlineDate = this.offlineDate;
    final depictedLabel = this.depictedLabel;
    final onDepictedChanged = this.onDepictedChanged;
    final blockLabel = this.blockLabel;
    final onBlockChanged = this.onBlockChanged;
    final note = this.note;
    final emergencyTitle = this.emergencyTitle;
    final availability = submitting
        ? KezinFieldAvailability.disabled
        : KezinFieldAvailability.enabled;
    KezinCheckboxSelection selection(bool value) => value
        ? KezinCheckboxSelection.checked
        : KezinCheckboxSelection.unchecked;
    return KezinProductFallbackWidth(
      width: KezinSize.productPanelWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing16,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          if (subject != null && subject.isNotEmpty)
            Text(
              subject,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          Text(
            reasonsTitle,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          KezinRadioGroup<String>(
            groupValue: selectedReasonId,
            onChanged: onReasonChanged,
            semanticLabel: reasonsTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final reason in reasons)
                  KezinRadio<String>(
                    value: reason.id,
                    label: reason.label,
                    availability: availability,
                  ),
              ],
            ),
          ),
          if (reasonError != null && reasonError.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Text(
                reasonError,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          if (depictedLabel != null &&
              depictedLabel.isNotEmpty &&
              onDepictedChanged != null)
            KezinCheckbox(
              selection: selection(depicted),
              onChanged: onDepictedChanged,
              availability: availability,
              label: depictedLabel,
              description: depictedDescription,
            ),
          comment,
          if (screenshotsLabel != null &&
              screenshotsLabel.isNotEmpty &&
              onAddScreenshots != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: screenshotsLabel,
                onPressed: submitting ? null : onAddScreenshots,
                type: KezinButtonType.text,
                size: KezinButtonSize.small,
                expand: false,
              ),
            ),
          KezinCheckbox(
            selection: selection(offline),
            onChanged: onOfflineChanged,
            availability: availability,
            label: offlineLabel,
            description: offlineDescription,
          ),
          if (offline && offlineDate != null) offlineDate,
          KezinCheckbox(
            selection: selection(contact),
            onChanged: onContactChanged,
            availability: availability,
            label: contactLabel,
            description: contactDescription,
          ),
          if (blockLabel != null &&
              blockLabel.isNotEmpty &&
              onBlockChanged != null)
            KezinCheckbox(
              selection: selection(block),
              onChanged: onBlockChanged,
              availability: availability,
              label: blockLabel,
              description: blockDescription,
            ),
          if (note != null && note.isNotEmpty)
            Text(
              note,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (emergencyTitle != null && emergencyTitle.isNotEmpty)
            KezinBanner(
              title: emergencyTitle,
              tone: KezinBannerTone.warning,
              primaryActionLabel: onEmergencyAction == null
                  ? null
                  : emergencyActionLabel,
              onPrimaryAction: submitting ? null : onEmergencyAction,
            ),
          KezinButton(
            label: submitLabel,
            onPressed: onSubmit,
            loading: submitting,
          ),
          KezinButton(
            label: cancelLabel,
            onPressed: submitting ? null : onCancel,
            type: KezinButtonType.outlined,
          ),
        ],
      ),
    );
  }
}
