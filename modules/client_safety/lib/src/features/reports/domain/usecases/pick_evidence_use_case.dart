import 'package:client_safety/src/features/reports/domain/repositories/evidence_picker.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Lets the user pick up to the given number of screenshots (BRQ-11 S1).
@lazySingleton
class PickEvidenceUseCase extends UseCase<List<AppPickedFile>, int> {
  PickEvidenceUseCase(this._picker);

  final EvidencePicker _picker;

  @override
  FutureEither<List<AppPickedFile>> call(int params) => _picker.pick(params);
}
