import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._sessionStore);

  final StaffSessionStore _sessionStore;

  @override
  StaffMember? currentStaff() => _sessionStore.staff;

  @override
  Future<void> signOut() async => _sessionStore.clear();
}
