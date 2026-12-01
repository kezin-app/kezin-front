import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
import 'package:admin_compliance/src/features/home/domain/usecases/get_compliance_entries_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'compliance_home_event.dart';
part 'compliance_home_state.dart';

/// The start of the compliance section: which screens the role sees.
@injectable
class ComplianceHomeBloc
    extends Bloc<ComplianceHomeEvent, ComplianceHomeState> {
  ComplianceHomeBloc(this._getComplianceEntriesUseCase)
    : super(const ComplianceHomeState()) {
    on<ComplianceHomeStartedEvent>(_onStarted);
  }

  final GetComplianceEntriesUseCase _getComplianceEntriesUseCase;

  Future<void> _onStarted(
    ComplianceHomeStartedEvent event,
    Emitter<ComplianceHomeState> emit,
  ) async {
    emit(const ComplianceHomeState(status: StateStatus.loading()));
    final result = await _getComplianceEntriesUseCase(const NoParams());
    result.fold(
      (failure) =>
          emit(ComplianceHomeState(status: StateStatus.error(failure))),
      (entries) => emit(
        ComplianceHomeState(
          status: const StateStatus.success(),
          entries: entries,
        ),
      ),
    );
  }
}
