import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_archive/stop_word_archive_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_create/stop_word_create_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_update/stop_word_update_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_words/stop_words_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_words_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The stop-word list (BRQ-04 S5, R11; BRQ-13 4.3), at
/// `/home/moderation/stop-words`: the KZ, RU and EN terms that screen events
/// before publication, which a moderator adds, edits and removes.
@RoutePage()
class AdminStopWordsScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminStopWordsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<StopWordsBloc>()..add(const StopWordsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<StopWordCreateBloc>()),
      BlocProvider(create: (context) => sl<StopWordUpdateBloc>()),
      BlocProvider(create: (context) => sl<StopWordArchiveBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const StopWordsView();
}
