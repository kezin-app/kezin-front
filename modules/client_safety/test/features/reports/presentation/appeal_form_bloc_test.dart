import 'package:client_safety/src/features/reports/domain/entities/appeal_target.dart';
import 'package:client_safety/src/features/reports/domain/usecases/create_appeal_use_case.dart';
import 'package:client_safety/src/features/reports/domain/usecases/pick_evidence_use_case.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/appeal_form/appeal_form_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCreate extends Mock implements CreateAppealUseCase {}

class _MockPick extends Mock implements PickEvidenceUseCase {}

AppPickedFile _file(String name) =>
    AppPickedFile(bytes: const [1], filename: name, sourcePath: '/$name');

void main() {
  late _MockPick pick;
  late AppealFormBloc bloc;

  setUp(() {
    pick = _MockPick();
    bloc = AppealFormBloc(
      const AppealTarget(appealCaseId: 'd-1'),
      _MockCreate(),
      pick,
    );
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('adds screenshots up to 3 and removes one', () async {
    when(() => pick(any())).thenAnswer(
      (_) async => Right([_file('a'), _file('b'), _file('c'), _file('d')]),
    );

    bloc.add(const AppealFormEvent.screenshotsRequested());
    await settle();
    expect(bloc.state.files.map((f) => f.filename), ['a', 'b', 'c']);

    bloc.add(const AppealFormEvent.screenshotsRequested());
    await settle();
    verify(() => pick(any())).called(1);

    bloc.add(const AppealFormEvent.screenshotRemoved(1));
    await settle();
    expect(bloc.state.files.map((f) => f.filename), ['a', 'c']);
  });
}
