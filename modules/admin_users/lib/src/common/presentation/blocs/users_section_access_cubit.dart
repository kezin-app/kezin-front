import 'package:admin_users/src/common/domain/entities/users_section_access.dart';
import 'package:admin_users/src/common/domain/usecases/get_users_section_access_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// What the role may open from the users section. Known from the first
/// frame, so the section navigation does not change after it is shown.
@injectable
class UsersSectionAccessCubit extends Cubit<UsersSectionAccess> {
  UsersSectionAccessCubit(GetUsersSectionAccessUseCase getUsersSectionAccess)
    : super(getUsersSectionAccess());
}
