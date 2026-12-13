import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// Calls [onReturn] each time the page around [child] comes back into view:
/// a page pushed over it was left, or the user returned to its section. A
/// list that was acted on from another page shows the new state this way.
class ReloadOnReturn extends StatefulWidget {
  const ReloadOnReturn({
    required this.onReturn,
    required this.child,
    super.key,
  });

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<ReloadOnReturn> createState() => _ReloadOnReturnState();
}

class _ReloadOnReturnState extends State<ReloadOnReturn> {
  StackRouter? _root;
  RouteData<dynamic>? _route;
  Listenable? _history;
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_root != null) return;
    _route = context.routeData;
    final root = context.router.root;
    _root = root;
    // The history hears every change of the address, also one made by a
    // router nested below the root.
    _history = root.navigationHistory..addListener(_onNavigation);
  }

  @override
  void dispose() {
    _history?.removeListener(_onNavigation);
    super.dispose();
  }

  void _onNavigation() {
    final root = _root;
    final route = _route;
    if (root == null || route == null || !mounted) return;
    final visible = root.isRouteDataActive(route);
    if (visible && !_visible) widget.onReturn();
    _visible = visible;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
