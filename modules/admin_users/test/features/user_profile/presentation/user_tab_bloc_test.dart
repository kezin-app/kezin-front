import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/profile_fixtures.dart';

class _MockLoadTab extends Mock implements LoadUserTabUseCase {}

void main() {
  late _MockLoadTab useCase;

  setUpAll(
    () => registerFallbackValue(
      const LoadUserTabParams(userId: 'u', tab: UserProfileTab.blocksBy),
    ),
  );
  setUp(() => useCase = _MockLoadTab());

  test('loads a tab, a page and keeps rows when a reload fails', () async {
    when(() => useCase(any())).thenAnswer(
      (_) async => Right(tabPage(const ['A'], totalPages: 2)),
    );
    final bloc = UserTabBloc(useCase)
      ..add(
        const UserTabStartedEvent(userId: 'u', tab: UserProfileTab.reportsBy),
      );
    await pumpEventQueue();
    expect(bloc.state.rows, hasLength(1));
    expect(bloc.state.totalPages, 2);

    when(() => useCase(any())).thenAnswer(
      (_) async => const Left(UnauthorizedFailure(source: 't')),
    );
    bloc.add(const UserTabPageChangedEvent(2));
    await pumpEventQueue();
    expect(bloc.state.rows, hasLength(1));
    expect(bloc.state.page, 1);
    expect(bloc.state.failure, isNotNull);
    verify(
      () => useCase(
        const LoadUserTabParams(
          userId: 'u',
          tab: UserProfileTab.reportsBy,
          page: 2,
        ),
      ),
    ).called(1);
    await bloc.close();
  });
}
