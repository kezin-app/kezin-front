import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log/action_log_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/log_fixtures.dart';

class _MockList extends Mock implements ListActionLogUseCase {}

void main() {
  late _MockList list;

  setUpAll(() => registerFallbackValue(const ListActionLogParams()));

  setUp(() {
    list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(pageOf([actionEntry()], totalPages: 2)),
    );
  });

  blocTest<ActionLogBloc, ActionLogState>(
    'starts on page 1 and keeps what the server answers',
    build: () => ActionLogBloc(list),
    act: (bloc) => bloc.add(const ActionLogStartedEvent()),
    verify: (bloc) {
      expect(bloc.state.status.isSuccess, isTrue);
      expect(bloc.state.items, hasLength(1));
      expect(bloc.state.totalPages, 2);
    },
  );

  blocTest<ActionLogBloc, ActionLogState>(
    'a filter change starts again at page 1 with the filter',
    build: () => ActionLogBloc(list),
    act: (bloc) async {
      bloc.add(const ActionLogStartedEvent());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const ActionLogPageChangedEvent(2))
        ..add(
          const ActionLogFilterChangedEvent(
            ActionLogFilter(emergencyOnly: true),
          ),
        );
    },
    verify: (bloc) {
      final last =
          verify(() => list(captureAny())).captured.last as ListActionLogParams;
      expect(last.page, 1);
      expect(last.filter.emergencyOnly, isTrue);
      expect(bloc.state.filter.emergencyOnly, isTrue);
    },
  );

  blocTest<ActionLogBloc, ActionLogState>(
    'a failure keeps the page already shown',
    build: () => ActionLogBloc(list),
    act: (bloc) async {
      bloc.add(const ActionLogStartedEvent());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      when(() => list(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      bloc.add(const ActionLogRefreshedEvent());
    },
    verify: (bloc) {
      expect(bloc.state.failure, isA<NoConnectionFailure>());
      expect(bloc.state.items, hasLength(1));
    },
  );
}
