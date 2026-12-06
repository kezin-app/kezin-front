import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/features/event_page/domain/usecases/decline_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_received_invitation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/report_invitation_spam_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetReceivedInvitationUseCase {}

class _MockDecline extends Mock implements DeclineInvitationUseCase {}

class _MockReport extends Mock implements ReportInvitationSpamUseCase {}

const _invitation = ReceivedInvitation(
  invitationId: 'i-1',
  eventId: 'e-1',
  senderId: 'u-9',
  senderName: 'Aru',
);

void main() {
  late _MockGet get;
  late _MockReport report;
  late ReceivedInvitationBloc bloc;

  setUpAll(() {
    registerFallbackValue(const EventIdParams('x'));
    registerFallbackValue(const InvitationIdParams('x'));
  });

  setUp(() {
    get = _MockGet();
    report = _MockReport();
    bloc = ReceivedInvitationBloc('e-1', get, _MockDecline(), report);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('a report keeps the sender to offer blocking (BRQ-07 S4)', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(_invitation));
    when(() => report(any())).thenAnswer((_) async => const Right('C-17'));

    bloc.add(const ReceivedInvitationEvent.loaded());
    await settle();
    bloc.add(const ReceivedInvitationEvent.reportPressed());
    await settle();

    expect(bloc.state.invitation, isNull);
    expect(bloc.state.caseNumber, 'C-17');
    expect(bloc.state.reportSerial, 1);
    expect(bloc.state.reportedInvitation?.senderId, 'u-9');
    expect(bloc.state.reportedInvitation?.senderName, 'Aru');
  });
}
