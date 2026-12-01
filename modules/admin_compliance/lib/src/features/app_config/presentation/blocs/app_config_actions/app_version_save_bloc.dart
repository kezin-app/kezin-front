import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_app_version_use_case.dart';
import 'package:injectable/injectable.dart';

/// Saves the latest and minimum version of a platform (BRQ-01 S9, R15).
@injectable
class AppVersionSaveBloc extends SubmitBloc<AppVersionEdit, AppConfig> {
  AppVersionSaveBloc(UpdateAppVersionUseCase super.useCase);
}
