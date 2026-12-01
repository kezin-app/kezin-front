import 'package:admin_users/src/features/user_search/domain/entities/users_section_access.dart';
import 'package:admin_users/src/features/user_search/domain/usecases/get_users_section_access_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Loads what the role may open from the users section; the state holds the
/// no-access value until it answers.
@injectable
class UsersSectionAccessBloc
    extends Bloc<UsersSectionAccessStarted, UsersSectionAccess> {
  UsersSectionAccessBloc(this._getUsersSectionAccessUseCase)
    : super(const UsersSectionAccess()) {
    on<UsersSectionAccessStarted>((event, emit) async {
      final result = await _getUsersSectionAccessUseCase(const NoParams());
      result.fold((_) {}, emit.call);
    });
  }

  final GetUsersSectionAccessUseCase _getUsersSectionAccessUseCase;
}

final class UsersSectionAccessStarted {
  const UsersSectionAccessStarted();
}
