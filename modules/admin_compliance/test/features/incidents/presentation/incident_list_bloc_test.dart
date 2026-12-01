import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

class _MockList extends Mock implements ListIncidentsUseCase {}

void main() {
  late _MockList list;
  late IncidentListBloc bloc;

  setUpAll(() => registerFallbackValue(const IncidentListQuery()));

  setUp(() {
    list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(pageOf([incidentSummary()], totalPages: 3)),
    );
    bloc = IncidentListBloc(list);
  });

  tearDown(() => bloc.close());

  Future<IncidentListQuery> lastQuery() async {
    await pumpEventQueue();
    return verify(() => list(captureAny())).captured.last as IncidentListQuery;
  }

  test('starts on the newest discovery', () async {
    bloc.add(const IncidentListStartedEvent());
    final query = await lastQuery();
    expect(query.sortKey, IncidentSortKey.discoveredAt);
    expect(query.ascending, isFalse);
    expect(bloc.state.items.length, 1);
    expect(bloc.state.totalPages, 3);
  });

  test('a new column starts, the same column reverses', () async {
    bloc.add(
      const IncidentListSortChangedEvent(IncidentSortKey.authorityDueAt),
    );
    expect((await lastQuery()).ascending, isTrue);
    bloc.add(
      const IncidentListSortChangedEvent(IncidentSortKey.authorityDueAt),
    );
    expect((await lastQuery()).ascending, isFalse);
    bloc.add(const IncidentListSortChangedEvent(IncidentSortKey.discoveredAt));
    final query = await lastQuery();
    expect(query.sortKey, IncidentSortKey.discoveredAt);
    expect(query.ascending, isFalse);
  });

  test('a status or a sort goes back to page one, a page keeps both', () async {
    bloc.add(const IncidentListPageChangedEvent(3));
    expect((await lastQuery()).page, 3);
    bloc.add(const IncidentListStatusChangedEvent(IncidentStatus.contained));
    var query = await lastQuery();
    expect(query.page, 1);
    expect(query.status, IncidentStatus.contained);
    bloc.add(const IncidentListPageChangedEvent(2));
    query = await lastQuery();
    expect(query.status, IncidentStatus.contained);
  });
}
