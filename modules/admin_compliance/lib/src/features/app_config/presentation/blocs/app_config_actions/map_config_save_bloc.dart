import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_map_config_use_case.dart';
import 'package:injectable/injectable.dart';

/// Saves the map configuration (BRQ-14 S3 step 4, R7).
@injectable
class MapConfigSaveBloc extends SubmitBloc<MapConfig, MapConfig> {
  MapConfigSaveBloc(UpdateMapConfigUseCase super.useCase);
}
