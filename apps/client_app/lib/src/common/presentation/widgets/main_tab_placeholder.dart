import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The empty state of a main tab whose feature is not built yet (the Feed
/// until Epic 103, My events until Epic 107, Notifications until Epic
/// 110): `KezinAnswerPage` empty, no requests.
class MainTabPlaceholder extends StatelessWidget {
  const MainTabPlaceholder({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: KezinAnswerPage(
      status: KezinAnswerPageStatus.empty,
      title: title,
      description: description,
    ),
  );
}
