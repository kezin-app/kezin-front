import 'dart:async';

import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/features/session/domain/analytics/session_events.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The signed-in staff member, or null when no session is open.
@lazySingleton
class GetCurrentSessionUseCase extends UseCase<StaffMember?, NoParams> {
  GetCurrentSessionUseCase(this._repository);

  final SessionRepository _repository;

  @override
  FutureEither<StaffMember?> call(NoParams params) async {
    final staff = _repository.currentStaff();
    unawaited(
      Analytics.track(
        GetCurrentSessionUseCaseEvent.success(
          properties: {
            'session_state': staff == null ? 'missing' : 'authenticated',
          },
        ),
      ),
    );
    return Right(staff);
  }
}
