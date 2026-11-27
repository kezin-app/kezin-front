import 'package:admin_auth/src/common/config/constants/admin_auth_api_endpoints.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Interim session endpoints (`GET /users/me`, `POST /auth/logout`); replaced
/// by the staff session client in story 201.4.
abstract class SessionRemoteDataSource {
  Future<UserModel> getCurrentUser({ApiCancelToken? cancelToken});

  Future<void> signOut();
}

@Singleton(as: SessionRemoteDataSource)
class SessionRemoteDataSourceImpl implements SessionRemoteDataSource {
  SessionRemoteDataSourceImpl(@Named('protectedApiClient') this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserModel> getCurrentUser({ApiCancelToken? cancelToken}) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      AdminAuthApiEndpoints.me,
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Missing user response data');
    }
    return UserModel.fromJson(data);
  }

  @override
  Future<void> signOut() async {
    await _apiClient.post<Map<String, dynamic>>(AdminAuthApiEndpoints.logOut);
  }
}
