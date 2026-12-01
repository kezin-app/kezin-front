import 'dart:async';

import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/district_picker_sheet.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_explanation_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the sheet [NearYouBloc] asks for (the explanation or the district
/// picker), reports what the person did, and re-reads the permission when
/// the app returns to the foreground (for example from the settings).
///
/// The feed places it above the "near you" entry and gives [cityId], the
/// city of the person (a user's profile city or the guest's choice) and
/// [createPickerBloc] (the injected factory).
class NearYouPromptListener extends StatefulWidget {
  const NearYouPromptListener({
    required this.cityId,
    required this.createPickerBloc,
    required this.child,
    super.key,
  });

  final String cityId;
  final DistrictPickerBloc Function() createPickerBloc;
  final Widget child;

  @override
  State<NearYouPromptListener> createState() => _NearYouPromptListenerState();
}

class _NearYouPromptListenerState extends State<NearYouPromptListener>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<NearYouBloc>().add(const NearYouEvent.resumed());
    }
  }

  Future<void> _show(NearYouPrompt prompt) async {
    final bloc = context.read<NearYouBloc>();
    switch (prompt) {
      case NearYouPrompt.none:
        return;
      case NearYouPrompt.explanation:
        final allowed = await NearYouExplanationSheet.show(context);
        bloc.add(
          allowed ?? false
              ? const NearYouEvent.explanationAccepted()
              : const NearYouEvent.explanationDismissed(),
        );
      case NearYouPrompt.districtPicker:
        final districtId = await DistrictPickerSheet.show(
          context,
          cityId: widget.cityId,
          create: widget.createPickerBloc,
        );
        bloc.add(
          districtId == null
              ? const NearYouEvent.pickerDismissed()
              : NearYouEvent.districtPicked(districtId),
        );
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<NearYouBloc, NearYouState>(
    listenWhen: (previous, current) =>
        previous.prompt != current.prompt &&
        current.prompt != NearYouPrompt.none,
    listener: (context, state) => unawaited(_show(state.prompt)),
    child: widget.child,
  );
}
