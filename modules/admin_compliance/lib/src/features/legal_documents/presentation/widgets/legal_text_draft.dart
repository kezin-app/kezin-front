import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:material_ui/material_ui.dart';

/// What staff typed for one language of a draft. It outlives the language tab:
/// it lasts until the text is saved or the page is left.
class LegalTextDraft {
  LegalTextDraft(LegalDocumentText? text)
    : basedOn = text?.updatedAt,
      title = TextEditingController(text: text?.title),
      summary = TextEditingController(text: text?.summary),
      body = TextEditingController(text: text?.body) {
    _stored = _typed;
  }

  /// The save time of the server text the draft started from.
  final DateTime? basedOn;

  final TextEditingController title;
  final TextEditingController summary;
  final TextEditingController body;

  /// The texts as the server has them.
  late (String, String, String) _stored;

  (String, String, String) get _typed =>
      (title.text.trim(), summary.text.trim(), body.text.trim());

  /// Whether something was typed that the server does not have.
  bool get isDirty => _typed != _stored;

  /// Takes what was typed as stored when [saved] is the same text.
  void settle(LegalDocumentText? saved) {
    if (saved == null) return;
    final stored = (
      saved.title.trim(),
      saved.summary.trim(),
      saved.body.trim(),
    );
    if (stored == _typed) _stored = stored;
  }

  void dispose() {
    title.dispose();
    summary.dispose();
    body.dispose();
  }
}
