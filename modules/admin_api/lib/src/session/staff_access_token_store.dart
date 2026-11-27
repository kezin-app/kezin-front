import 'package:injectable/injectable.dart';

/// The staff access token, kept in memory only (Decision D-8): it is never
/// written to storage, so a reload starts without one. The refresh token is
/// the httpOnly cookie `kezin_staff_refresh`, which the app never touches.
@lazySingleton
class StaffAccessTokenStore {
  String? _token;

  String? get token => _token;

  // `save` / `clear` pair reads better than a setter here.
  // ignore: use_setters_to_change_properties
  void save(String token) => _token = token;

  void clear() => _token = null;
}
