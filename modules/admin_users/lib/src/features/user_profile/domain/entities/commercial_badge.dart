import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:equatable/equatable.dart';

/// The Commercial badge after a change.
final class CommercialBadge extends Equatable {
  const CommercialBadge({
    required this.isCommercial,
    this.setBy,
    this.setAt,
  });

  final bool isCommercial;
  final UserCommercialSetBy? setBy;
  final DateTime? setAt;

  @override
  List<Object?> get props => [isCommercial, setBy, setAt];
}
