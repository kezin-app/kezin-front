import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The screenshots attached to a report, each with a way to remove it.
class ReportEvidenceList extends StatelessWidget {
  const ReportEvidenceList({
    required this.files,
    required this.onRemove,
    this.enabled = true,
    super.key,
  });

  final List<AppPickedFile> files;
  final ValueChanged<int> onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) return const SizedBox.shrink();
    final text = context.kezinText;
    return Padding(
      padding: const EdgeInsets.only(bottom: KezinSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < files.length; i++)
            Row(
              children: [
                Expanded(
                  child: Text(
                    files[i].filename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium,
                  ),
                ),
                KezinButton(
                  label: context.l10n.reportFormScreenshotRemove(i + 1),
                  type: KezinButtonType.text,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: enabled ? () => onRemove(i) : null,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
