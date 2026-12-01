import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/update_parameter_use_case.dart';
import 'package:injectable/injectable.dart';

/// Changes the value of a server parameter (BRQ-04 A14).
@injectable
class ParameterSaveBloc extends SubmitBloc<ParameterEdit, ServerParameter> {
  ParameterSaveBloc(UpdateParameterUseCase super.useCase);
}
