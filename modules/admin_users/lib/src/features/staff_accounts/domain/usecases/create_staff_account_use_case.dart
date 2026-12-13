import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/failures/staff_account_input_failure.dart';
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Creates a staff account and returns its one-time setup link (BRQ-13 4.3,
/// A17, R11, D-10). Only the super admin does it. Before any request: the
/// e-mail must look like one and the name be 2 to 40 characters
/// ([StaffAccountInputFailure] says which field), and the emergency account
/// is allowed only with the super admin role
/// (`ADMIN_STAFF_EMERGENCY_ROLE_INVALID`).
@lazySingleton
class CreateStaffAccountUseCase
    extends UseCase<StaffAccountCreated, CreateStaffAccountParams> {
  CreateStaffAccountUseCase(this._repository, this._session);

  final StaffAccountRepository _repository;
  final AdminStaffSessionContract _session;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  FutureEither<StaffAccountCreated> call(
    CreateStaffAccountParams params,
  ) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final email = params.email.trim();
    final name = params.displayName.trim();
    final invalidEmail = email.length > 254 || !_email.hasMatch(email);
    final nameLength = name.runes.length;
    final invalidName = nameLength < 2 || nameLength > 40;
    if (invalidEmail || invalidName) {
      return Left(
        StaffAccountInputFailure(
          source: source,
          invalidEmail: invalidEmail,
          invalidName: invalidName,
        ),
      );
    }
    if (params.isEmergency && params.role != AdminStaffRole.superAdmin) {
      return Left(
        usersRefusal(source, 422, 'ADMIN_STAFF_EMERGENCY_ROLE_INVALID'),
      );
    }
    final result = await _repository.create(
      CreateStaffAccountParams(
        email: email,
        displayName: name,
        role: params.role,
        isEmergency: params.isEmergency,
      ),
    );
    unawaited(
      result.trackUsersUseCase(
        'create_staff_account',
        properties: {
          'role': params.role.name,
          'is_emergency': params.isEmergency,
        },
      ),
    );
    return result;
  }
}
