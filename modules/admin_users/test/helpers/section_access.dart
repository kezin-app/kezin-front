import 'package:admin_users/src/common/domain/usecases/get_users_section_access_use_case.dart';
import 'package:admin_users/src/common/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockAccessUseCase extends Mock implements GetUsersSectionAccessUseCase {}

/// Gives [child] the section access its page header reads, with nothing
/// loaded: only the screen itself and the users are listed.
class SectionAccessScope extends StatelessWidget {
  const SectionAccessScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => UsersSectionAccessBloc(_MockAccessUseCase()),
    child: child,
  );
}
