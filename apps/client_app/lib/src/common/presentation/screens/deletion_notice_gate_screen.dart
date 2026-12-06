import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

/// Page behind the `ClientAuthPaths` gate path of the same name. The router
/// guard turns the path into the root stack state and blocks the navigation,
/// so this page is never built.
@RoutePage()
class DeletionNoticeGateScreen extends StatelessWidget {
  const DeletionNoticeGateScreen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
