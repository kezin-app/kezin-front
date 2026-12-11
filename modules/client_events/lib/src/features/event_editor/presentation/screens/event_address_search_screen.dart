import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/address_search_view.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// «Ввести адрес» (BRQ-04 S7.5, A21): the Event Location as an address, for
/// a place that is not in the catalog. Closes with the chosen
/// [DraftLocation]; closing without a choice returns null.
@RoutePage()
class EventAddressSearchScreen extends StatelessWidget {
  const EventAddressSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (context) => context.di<AddressSearchBloc>(),
      child: Scaffold(
        appBar: KezinModalAppBar(
          title: l10n.eventPlaceAddressTitle,
          cancelLabel: l10n.eventEditorCancel,
          onCancel: () => unawaited(context.router.maybePop()),
        ),
        body: SafeArea(
          top: false,
          child: AddressSearchView(
            onPicked: (location) =>
                unawaited(context.router.maybePop(location)),
          ),
        ),
      ),
    );
  }
}
