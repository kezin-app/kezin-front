import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reports a failed Save of a feed card once with a Snackbar; the toggle has
/// already gone back. Needs a [FeedSaveBloc] above it.
class FeedSaveFailureListener extends StatelessWidget {
  const FeedSaveFailureListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<FeedSaveBloc, FeedSaveState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: state.failedToSave
              ? context.l10n.feedSaveFailedAdd
              : context.l10n.feedSaveFailedRemove,
        ),
        child: child,
      );
}
