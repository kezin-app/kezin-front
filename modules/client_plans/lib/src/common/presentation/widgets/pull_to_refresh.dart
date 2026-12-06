import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Pull to refresh for a list of My events: [builder] gets the physics that
/// let a short list be pulled. The spinner opens below the tabs.
///
/// [reload] adds the load event; the spinner goes away once [isLoading] is
/// false again.
class PullToRefresh<B extends StateStreamable<S>, S> extends StatelessWidget {
  const PullToRefresh({
    required this.reload,
    required this.isLoading,
    required this.builder,
    super.key,
  });

  final void Function(B bloc) reload;
  final bool Function(S state) isLoading;
  final Widget Function(ScrollPhysics physics) builder;

  @override
  Widget build(BuildContext context) => KezinRefreshIndicator(
    onRefresh: () {
      final bloc = context.read<B>();
      reload(bloc);
      return bloc.stream.firstWhere((state) => !isLoading(state));
    },
    child: builder(
      AlwaysScrollableScrollPhysics(
        parent: ScrollConfiguration.of(context).getScrollPhysics(context),
      ),
    ),
  );
}
