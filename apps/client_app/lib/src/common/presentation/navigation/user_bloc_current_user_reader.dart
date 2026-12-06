import 'package:client_profile/client_profile.dart';
import 'package:shared/shared.dart';

/// Reads the signed-in user's id from the [UserBloc].
class UserBlocCurrentUserReader implements CurrentUserReader {
  const UserBlocCurrentUserReader(this._userBloc);

  final UserBloc _userBloc;

  @override
  String? get userId => _userBloc.state.user?.id;
}
