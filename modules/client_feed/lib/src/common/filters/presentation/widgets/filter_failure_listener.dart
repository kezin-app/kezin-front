import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Shows a snackbar when the filters could not be saved. Needs a
/// [FeedFiltersBloc] above it.
class FilterFailureListener extends StatelessWidget {
  const FilterFailureListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<FeedFiltersBloc, FeedFiltersState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: (context, state) {
          final failure = state.failure;
          if (failure == null) return;
          KezinSnackbar.show(
            context,
            message: failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        },
        child: child,
      );
}
