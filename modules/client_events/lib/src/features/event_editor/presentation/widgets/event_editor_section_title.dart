import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// A heading of a group of fields of the event form ("When", "Where").
class EventEditorSectionTitle extends StatelessWidget {
  const EventEditorSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: context.kezinText.headlineSmall),
  );
}
