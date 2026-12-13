import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:material_ui/material_ui.dart';

/// What staff typed for one language of a draft. It outlives the language tab:
/// it lasts until the text is saved or the page is left.
class LegalTextDraft {
  LegalTextDraft(LegalDocumentText? text)
    : basedOn = text?.updatedAt,
      title = TextEditingController(text: text?.title),
      summary = TextEditingController(text: text?.summary),
      body = TextEditingController(text: text?.body);

  /// The save time of the server text the draft started from.
  final DateTime? basedOn;

  final TextEditingController title;
  final TextEditingController summary;
  final TextEditingController body;

  void dispose() {
    title.dispose();
    summary.dispose();
    body.dispose();
  }
}
