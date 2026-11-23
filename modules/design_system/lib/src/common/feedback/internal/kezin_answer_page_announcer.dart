import 'dart:async';

import 'package:design_system/src/common/feedback/kezin_answer_page.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Announces [message] once when the page around it goes from
/// [KezinAnswerPageStatus.loading] to a result, so screen-reader users hear
/// the outcome of the work they waited for. The loading copy itself is a
/// live region; a result shown directly is read with the page.
class KezinAnswerPageAnnouncer extends StatefulWidget {
  const KezinAnswerPageAnnouncer({
    required this.status,
    required this.message,
    required this.child,
    super.key,
  });

  final KezinAnswerPageStatus status;
  final String message;
  final Widget child;

  @override
  State<KezinAnswerPageAnnouncer> createState() =>
      _KezinAnswerPageAnnouncerState();
}

class _KezinAnswerPageAnnouncerState extends State<KezinAnswerPageAnnouncer> {
  @override
  void didUpdateWidget(KezinAnswerPageAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status == KezinAnswerPageStatus.loading &&
        widget.status != KezinAnswerPageStatus.loading) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.message,
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
