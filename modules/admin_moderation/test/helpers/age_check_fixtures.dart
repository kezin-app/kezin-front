import 'package:admin_moderation/src/features/case/domain/usecases/resolve_age_check_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockResolveAgeCheck extends Mock implements ResolveAgeCheckUseCase {}

/// A `CaseAgeCheckBloc` that is never asked to decide: a harness of the case
/// view needs one above it.
BlocProvider<CaseAgeCheckBloc> idleAgeCheckProvider() => BlocProvider(
  create: (_) => CaseAgeCheckBloc(MockResolveAgeCheck()),
);
