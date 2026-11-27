import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_app/src/common/presentation/widgets/main_tab_placeholder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Feed tab, open to guests (BRQ-01 R18, AC21). An empty placeholder
/// until the feed module arrives (Epic 103).
@RoutePage()
class FeedTabScreen extends StatelessWidget {
  const FeedTabScreen({super.key});

  @override
  Widget build(BuildContext context) => MainTabTickerMode(
    child: MainTabPlaceholder(
      title: context.l10n.feedPlaceholderTitle,
      description: context.l10n.feedPlaceholderDescription,
    ),
  );
}
