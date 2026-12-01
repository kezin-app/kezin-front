import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/set_commercial_badge_use_case.dart';
import 'package:injectable/injectable.dart';

@injectable
class CommercialBadgeBloc
    extends UserMutationBloc<CommercialBadgeParams, CommercialBadge> {
  CommercialBadgeBloc(SetCommercialBadgeUseCase super.useCase);
}
