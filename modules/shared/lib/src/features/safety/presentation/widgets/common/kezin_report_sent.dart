import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_product_fallback_width.dart';

/// `Product/Shared/ReportForm` `Step=Sent`: the automatic acknowledgment
/// of a report (BRQ-11 S1 step 3, R2, AC1).
///
/// Content only (decision C1). Column gap 16: the 48 `Status/Success`
/// glyph in `Primary`, [title] (`headline/small`, a header, announced
/// politely), [body] (`body/large`), [details] (`body/medium`, `On Surface
/// Variant`: the case number and the reply deadline, for example «Номер
/// обращения KZ-2026-000123 · ответ до 21 марта», decision R7) and the
/// full-width `Button/Primary` [doneLabel]. Every text is the screen's.
/// Without a width bound it takes the Figma 560.
class KezinReportSent extends StatelessWidget {
  const KezinReportSent({
    required this.title,
    required this.body,
    required this.doneLabel,
    required this.onDone,
    this.details,
    super.key,
  });

  /// «Жалоба отправлена».
  final String title;
  final String body;
  final String? details;

  /// «Готово».
  final String doneLabel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final details = this.details;
    return KezinProductFallbackWidth(
      width: KezinSize.productPanelWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing16,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: KezinIcon(
              KezinIcons.statusSuccess,
              size: KezinSize.reportSentIcon,
              color: scheme.primary,
            ),
          ),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          Text(body, style: text.bodyLarge?.copyWith(color: scheme.onSurface)),
          if (details != null && details.isNotEmpty)
            Text(
              details,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          KezinButton(label: doneLabel, onPressed: onDone),
        ],
      ),
    );
  }
}
