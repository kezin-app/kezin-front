import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/get_legal_version_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'legal_version_event.dart';
part 'legal_version_state.dart';

/// One version of a legal document with its texts (BRQ-14 S2).
@injectable
class LegalVersionBloc extends Bloc<LegalVersionEvent, LegalVersionState> {
  LegalVersionBloc(this._getLegalVersionUseCase)
    : super(const LegalVersionState()) {
    on<LegalVersionStartedEvent>((event, emit) {
      _versionId = event.versionId;
      return _load(emit);
    });
    on<LegalVersionRefreshedEvent>((event, emit) => _load(emit));
  }

  final GetLegalVersionUseCase _getLegalVersionUseCase;
  String? _versionId;

  Future<void> _load(Emitter<LegalVersionState> emit) async {
    final versionId = _versionId;
    if (versionId == null) return;
    final previous = state;
    emit(
      LegalVersionState(
        status: const StateStatus.loading(),
        document: previous.document,
      ),
    );
    final result = await _getLegalVersionUseCase(versionId);
    result.fold(
      (failure) => emit(
        LegalVersionState(
          status: StateStatus.error(failure),
          document: previous.document,
        ),
      ),
      (document) => emit(
        LegalVersionState(
          status: const StateStatus.success(),
          document: document,
        ),
      ),
    );
  }
}
