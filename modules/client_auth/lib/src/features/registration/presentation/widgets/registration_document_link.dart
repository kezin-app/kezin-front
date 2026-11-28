import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// A link to a legal document (BRQ-01 S5.1): opens the document's [title]
/// and [summary] in a `KezinBottomSheet` until the full text can be read
/// from `legal_documents_get_document` (D3).
class RegistrationDocumentLink extends StatelessWidget {
  const RegistrationDocumentLink({
    required this.label,
    required this.title,
    required this.summary,
    super.key,
  });

  final String label;
  final String title;
  final String summary;

  @override
  Widget build(BuildContext context) => KezinButton(
    label: label,
    type: KezinButtonType.text,
    expand: false,
    onPressed: () => unawaited(
      KezinBottomSheet.show<void>(
        context,
        useRootNavigator: true,
        builder: (_) => KezinBottomSheet<void>(title: title, content: summary),
      ),
    ),
  );
}
