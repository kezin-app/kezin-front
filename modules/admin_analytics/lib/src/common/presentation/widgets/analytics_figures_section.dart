import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/ui_desktop.dart';

/// The main figures of a screen under a [title] of the same level as the
/// tables below. The figures are the server's.
class AnalyticsFiguresSection extends StatelessWidget {
  const AnalyticsFiguresSection({
    required this.title,
    required this.facts,
    required this.minColumnWidth,
    this.description,
    super.key,
  });

  final String title;

  /// How the figures were made, when it matters.
  final String? description;
  final List<KezinCaseFact> facts;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinTableHeader(title: title, description: description),
        KezinCaseFacts(
          emphasized: true,
          minColumnWidth: minColumnWidth,
          facts: facts,
        ),
      ],
    ),
  );
}
