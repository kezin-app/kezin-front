import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/reply_templates/reply_templates_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockReply extends Mock implements ReplyToCaseUseCase {}

class _MockTemplates extends Mock implements ListReplyTemplatesUseCase {}

final _params = ReplyToCaseParams(
  detail: caseDetail(),
  outcome: CaseOutcome.noViolationFound,
  templateId: 't-1',
  text: 'Text',
  applyToGroup: true,
);

void main() {
  late _MockReply reply;
  late _MockTemplates templates;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(_params);
    registerFallbackValue(const NoParams());
  });
  setUp(() {
    reply = _MockReply();
    templates = _MockTemplates();
  });

  blocTest<CaseReplyBloc, CaseReplyState>(
    'the replied case is held, with whether it went to the group',
    setUp: () => when(() => reply(any())).thenAnswer(
      (_) async => Right(caseDetail(status: ReportCaseStatus.answered)),
    ),
    build: () => CaseReplyBloc(reply),
    act: (bloc) => bloc.add(CaseReplySubmittedEvent(_params)),
    expect: () => [
      isA<CaseReplyState>().having(
        (s) => s.status.isLoading,
        'loading',
        isTrue,
      ),
      isA<CaseReplyState>()
          .having((s) => s.status, 'status', isA<SuccessStateStatus>())
          .having(
            (s) => s.replied?.status,
            'status',
            ReportCaseStatus.answered,
          )
          .having((s) => s.toGroup, 'toGroup', isTrue),
    ],
  );

  blocTest<CaseReplyBloc, CaseReplyState>(
    'a failure is held as the failure',
    setUp: () => when(() => reply(any())).thenAnswer(
      (_) async => const Left(UnauthorizedFailure(source: 'test')),
    ),
    build: () => CaseReplyBloc(reply),
    act: (bloc) => bloc.add(CaseReplySubmittedEvent(_params)),
    expect: () => [
      isA<CaseReplyState>(),
      isA<CaseReplyState>().having((s) => s.failure, 'failure', isNotNull),
    ],
  );

  blocTest<ReplyTemplatesBloc, ReplyTemplatesState>(
    'the templates are loaded once',
    setUp: () => when(() => templates(any())).thenAnswer(
      (_) async => const Right([
        ReplyTemplate(id: 't-1', title: 'Short', body: 'Hi'),
      ]),
    ),
    build: () => ReplyTemplatesBloc(templates),
    act: (bloc) async {
      bloc.add(const ReplyTemplatesRequestedEvent(ReportCaseKind.report));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ReplyTemplatesRequestedEvent(ReportCaseKind.report));
    },
    expect: () => [
      isA<ReplyTemplatesState>().having(
        (s) => s.status.isLoading,
        'loading',
        isTrue,
      ),
      isA<ReplyTemplatesState>().having(
        (s) => s.templates.single.id,
        'template',
        't-1',
      ),
    ],
    verify: (_) => verify(() => templates(any())).called(1),
  );

  blocTest<ReplyTemplatesBloc, ReplyTemplatesState>(
    'a failed load can be asked again',
    setUp: () {
      var calls = 0;
      when(() => templates(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Left(UnauthorizedFailure(source: 'test'))
            : const Right([
                ReplyTemplate(id: 't-1', title: 'Short', body: 'Hi'),
              ]);
      });
    },
    build: () => ReplyTemplatesBloc(templates),
    act: (bloc) async {
      bloc.add(const ReplyTemplatesRequestedEvent(ReportCaseKind.report));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ReplyTemplatesRequestedEvent(ReportCaseKind.report));
    },
    expect: () => [
      isA<ReplyTemplatesState>(),
      isA<ReplyTemplatesState>().having((s) => s.failure, 'failure', isNotNull),
      isA<ReplyTemplatesState>(),
      isA<ReplyTemplatesState>().having(
        (s) => s.templates.length,
        'templates',
        1,
      ),
    ],
  );
}
