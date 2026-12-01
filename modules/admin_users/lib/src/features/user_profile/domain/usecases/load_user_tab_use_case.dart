import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class LoadUserTabParams extends Equatable {
  const LoadUserTabParams({
    required this.userId,
    required this.tab,
    this.page = 1,
  });

  final String userId;
  final UserProfileTab tab;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [userId, tab, page];
}

/// Loads one list of a profile from its owning module (BRQ-13 S3 step 2).
/// All four roles read them (support read-only); with nobody signed in it
/// fails as unauthorized without a request. A `403` of one list stays that
/// list's own failure.
@lazySingleton
class LoadUserTabUseCase extends UseCase<UserTabPage, LoadUserTabParams> {
  LoadUserTabUseCase(this._repository, this._session);

  final UserProfileRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<UserTabPage> call(LoadUserTabParams params) async {
    if (_session.currentStaff == null) {
      return Left(UnauthorizedFailure(source: '$runtimeType.call'));
    }
    return _repository.loadTab(
      userId: params.userId,
      tab: params.tab,
      page: params.page < 1 ? 1 : params.page,
    );
  }
}
