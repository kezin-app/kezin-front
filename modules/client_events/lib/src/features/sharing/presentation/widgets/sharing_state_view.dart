import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// A [KezinStateView] that stays inside the screen at large text: centred
/// when it fits, scrolling when it does not (the state view itself neither
/// scrolls nor shrinks).
class SharingStateView extends StatelessWidget {
  const SharingStateView({
    required this.title,
    required this.description,
    this.illustration = StatusIllustration.empty,
    this.actionLabel,
    this.onAction,
    this.actionLoading = false,
    super.key,
  });

  final String title;
  final String description;
  final KezinIllustrationArt illustration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool actionLoading;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: KezinStateView(
        illustration: illustration,
        title: title,
        description: description,
        actionLabel: actionLabel,
        onAction: onAction,
        actionLoading: actionLoading,
      ),
    ),
  );
}
