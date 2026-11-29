import 'dart:async';

import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/invitation_file_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class GetInvitationFileParams extends Equatable {
  const GetInvitationFileParams(this.groupId);

  final String groupId;

  @override
  List<Object?> get props => [groupId];
}

/// Opens an invitation file (BRQ-13 S9 step 2) and works out what the
/// signed-in role may do: Support reads only (BRQ-13 4.2). The server stays
/// the authority on access: a `403` comes back as a failure.
@lazySingleton
class GetInvitationFileUseCase
    extends UseCase<OpenedInvitationFile, GetInvitationFileParams> {
  GetInvitationFileUseCase(this._repository, this._session);

  final InvitationFileRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<OpenedInvitationFile> call(
    GetInvitationFileParams params,
  ) async {
    final result = await _repository.getFile(params.groupId);
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            CaseUseCaseEvent.failure(
              'get_invitation_file',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (file) {
        final staff = _session.currentStaff;
        final canAct = staff != null && staff.role != AdminStaffRole.support;
        unawaited(
          Analytics.track(
            CaseUseCaseEvent.success(
              'get_invitation_file',
              properties: {'can_act': canAct, 'status': file.status.name},
            ),
          ),
        );
        return Right(OpenedInvitationFile(file: file, canAct: canAct));
      },
    );
  }
}
