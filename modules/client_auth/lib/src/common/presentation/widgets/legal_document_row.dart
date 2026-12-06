import 'dart:async';

import 'package:client_auth/src/common/presentation/widgets/legal_document_link.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A legal document shown as a list row with a trailing arrow (BRQ-01 S6.1):
/// tapping it opens the document in a bottom sheet, like
/// [LegalDocumentLink].
class LegalDocumentRow extends StatelessWidget {
  const LegalDocumentRow({
    required this.label,
    required this.summary,
    required this.documentType,
    super.key,
  });

  final String label;
  final String summary;

  /// Wire value of the contract's `LegalDocumentType`.
  final String documentType;

  @override
  Widget build(BuildContext context) => KezinListItem(
    label: label,
    trailingIcon: KezinIcons.arrowForward,
    onTap: () => unawaited(
      showLegalDocumentSheet(
        context,
        title: label,
        summary: summary,
        documentType: documentType,
      ),
    ),
  );
}
