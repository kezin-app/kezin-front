import 'dart:async';

import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/decline_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_received_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/report_invitation_spam_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockGetEventPage extends Mock implements GetEventPageUseCase {}

class MockGetMine extends Mock implements GetMyParticipationUseCase {}

class MockJoin extends Mock implements JoinEventUseCase {}

class MockJoinWaitlist extends Mock implements JoinWaitlistUseCase {}

class MockCancelRequest extends Mock implements CancelJoinRequestUseCase {}

class MockLeaveWaitlist extends Mock implements LeaveWaitlistUseCase {}

class MockLeave extends Mock implements LeaveEventUseCase {}

class MockConfirm extends Mock implements ConfirmAttendanceUseCase {}

class MockGate extends Mock implements BeforeFirstJoinGate {}

class MockGetReceived extends Mock implements GetReceivedInvitationUseCase {}

class MockDecline extends Mock implements DeclineInvitationUseCase {}

class MockReportSpam extends Mock implements ReportInvitationSpamUseCase {}

/// The use cases behind one event page, for widget tests.
class ParticipationHarness {
  final getEventPage = MockGetEventPage();
  final getMine = MockGetMine();
  final join = MockJoin();
  final joinWaitlist = MockJoinWaitlist();
  final cancelRequest = MockCancelRequest();
  final leaveWaitlist = MockLeaveWaitlist();
  final leave = MockLeave();
  final confirm = MockConfirm();
  final gate = MockGate();
  final getReceived = MockGetReceived();
  final decline = MockDecline();
  final reportSpam = MockReportSpam();

  ParticipationHarness() {
    // No invitation unless a test says so.
    when(() => getReceived(any())).thenAnswer((_) async => const Right(null));
  }

  late final EventPageBloc eventPage = EventPageBloc('e-1', getEventPage);
  late final ParticipationBloc participation = ParticipationBloc(
    'e-1',
    gate,
    getMine,
    join,
    joinWaitlist,
    cancelRequest,
    leaveWaitlist,
    leave,
    confirm,
  );

  late final ReceivedInvitationBloc receivedInvitation = ReceivedInvitationBloc(
    'e-1',
    getReceived,
    decline,
    reportSpam,
  );

  static void registerFallbacks() {
    registerFallbackValue(const GetEventPageParams('x'));
    registerFallbackValue(const EventIdParams('x'));
    registerFallbackValue(AcknowledgmentKind.participant);
    registerFallbackValue(JoinEventParams(eventId: 'x', gate: MockGate()));
  }

  /// Not awaited: a widget test runs on fake async time.
  void dispose() {
    unawaited(eventPage.close());
    unawaited(participation.close());
    unawaited(receivedInvitation.close());
  }

  /// Both blocs above [home], in an app with the product's localizations.
  Widget app({required Widget home, String locale = 'en'}) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: eventPage),
      BlocProvider.value(value: participation),
      BlocProvider.value(value: receivedInvitation),
    ],
    child: MaterialApp(
      locale: Locale(locale),
      theme: KezinTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientEventsLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientEventsLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  );
}
