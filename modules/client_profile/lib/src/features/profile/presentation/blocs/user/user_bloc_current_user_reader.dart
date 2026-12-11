import 'package:client_profile/src/features/profile/presentation/blocs/user/user_bloc.dart';
import 'package:shared/shared.dart';

/// Reads the signed-in user's id from the [UserBloc].
class UserBlocCurrentUserReader implements CurrentUserReader {
  const UserBlocCurrentUserReader(this._userBloc);

  final UserBloc _userBloc;

  @override
  String? get userId => _userBloc.state.user?.id;
}
