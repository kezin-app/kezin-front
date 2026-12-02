import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:client_events/src/features/event_page/domain/usecases/list_event_members_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_members/event_members_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockList extends Mock implements ListEventMembersUseCase {}

EventMember _member(String id, {bool organizer = false}) =>
    EventMember(userId: id, name: 'Name $id', isOrganizer: organizer);

void main() {
  late _MockList list;
  late EventMembersBloc bloc;

  setUpAll(() => registerFallbackValue(const ListEventMembersParams('x')));

  setUp(() {
    list = _MockList();
    bloc = EventMembersBloc('e-1', list);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('loads the first page, then appends the next one (S6)', () async {
    when(() => list(const ListEventMembersParams('e-1'))).thenAnswer(
      (_) async => Right(
        EventMemberPage(
          members: [_member('o', organizer: true), _member('a')],
          hasNext: true,
        ),
      ),
    );
    when(() => list(const ListEventMembersParams('e-1', page: 2))).thenAnswer(
      (_) async =>
          Right(EventMemberPage(members: [_member('b')], hasNext: false)),
    );

    bloc.add(const EventMembersEvent.started());
    await settle();
    expect(bloc.state.members.map((m) => m.userId), ['o', 'a']);
    expect(bloc.state.hasNext, isTrue);

    bloc.add(const EventMembersEvent.moreRequested());
    await settle();
    expect(bloc.state.members.map((m) => m.userId), ['o', 'a', 'b']);
    expect(bloc.state.hasNext, isFalse);

    bloc.add(const EventMembersEvent.moreRequested());
    await settle();
    verify(() => list(any())).called(2);
  });

  test('a refused list is an error and keeps what was loaded', () async {
    const refused = NoConnectionFailure(source: 't');
    when(() => list(any())).thenAnswer((_) async => const Left(refused));

    bloc.add(const EventMembersEvent.started());
    await settle();

    expect(bloc.state.status, const StateStatus.error(refused));
    expect(bloc.state.members, isEmpty);
  });
}
