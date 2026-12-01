import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/release_legal_hold_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class LegalHoldReleaseBloc
    extends UserMutationBloc<ReleaseLegalHoldParams, UserLegalHold> {
  LegalHoldReleaseBloc(ReleaseLegalHoldUseCase super.useCase);
}
