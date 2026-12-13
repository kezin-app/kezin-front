import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/create_data_request_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/execute_data_request_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/list_data_requests_use_case.dart';
import 'package:admin_users/src/features/data_requests/domain/usecases/verify_data_request_use_case.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_create_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_execute_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_verify_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_requests_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/widgets/data_requests_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/data_request_fixtures.dart';
import '../../../helpers/pump_users.dart';

class _MockList extends Mock implements ListDataRequestsUseCase {}

class _MockCreate extends Mock implements CreateDataRequestUseCase {}

class _MockVerify extends Mock implements VerifyDataRequestUseCase {}

class _MockExecute extends Mock implements ExecuteDataRequestUseCase {}

Failure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockList list;
  late _MockCreate create;
  late _MockVerify verifyCode;
  late _MockExecute execute;

  setUpAll(() {
    registerFallbackValue(const ListDataRequestsParams(userId: 'u'));
    registerFallbackValue(
      const CreateDataRequestParams(
        userId: 'u',
        kind: DataRequestKind.export,
        channel: DataRequestChannel.email,
      ),
    );
    registerFallbackValue(
      const VerifyDataRequestParams(userId: 'u', requestId: 'r', code: '1'),
    );
    registerFallbackValue(
      const ExecuteDataRequestParams(userId: 'u', requestId: 'r'),
    );
  });

  setUp(() {
    list = _MockList();
    create = _MockCreate();
    verifyCode = _MockVerify();
    execute = _MockExecute();
    sl
      ..registerFactory<DataRequestCreateBloc>(
        () => DataRequestCreateBloc(create),
      )
      ..registerFactory<DataRequestVerifyBloc>(
        () => DataRequestVerifyBloc(verifyCode),
      )
      ..registerFactory<DataRequestExecuteBloc>(
        () => DataRequestExecuteBloc(execute),
      );
  });

  tearDown(sl.reset);

  void answer(List<DataRequest> requests, {bool canManage = true}) =>
      when(() => list(any())).thenAnswer(
        (_) async => Right(
          OpenedDataRequests(
            page: requestPage(requests),
            canManage: canManage,
          ),
        ),
      );

  var backs = 0;

  Future<void> pump(WidgetTester tester) async {
    final bloc = DataRequestsBloc(list)
      ..add(const UserListStartedEvent(scope: 'user-1'));
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      BlocProvider.value(
        value: bloc,
        child: DataRequestsView(userId: 'user-1', onBack: () => backs++),
      ),
    );
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    answer([requestOf()]);
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('an unknown user says so and leads back', (tester) async {
    when(
      () => list(any()),
    ).thenAnswer((_) async => Left(_failure(404, 'USER_NOT_FOUND')));
    await pump(tester);

    expect(find.text('User not found'), findsOneWidget);
    expect(find.text('The users could not be loaded'), findsNothing);
    final before = backs;
    await tester.tap(find.text('Back').last);
    expect(backs, before + 1);
  });

  testWidgets('a malformed id says the user was not found', (tester) async {
    when(
      () => list(any()),
    ).thenAnswer((_) async => Left(_failure(422, 'VALIDATION_FAILED')));
    await pump(tester);

    expect(find.text('User not found'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('registers a request and shows it waiting for the code', (
    tester,
  ) async {
    answer([]);
    when(() => create(any())).thenAnswer((_) async => Right(requestOf()));
    await pump(tester);
    expect(find.text('No requests'), findsOneWidget);

    answer([requestOf()]);
    await tester.tap(find.text('New request'));
    await settle(tester);
    await tester.tap(find.text('Register and send code'));
    await settle(tester);

    final sent =
        verify(() => create(captureAny())).captured.single
            as CreateDataRequestParams;
    expect(sent.kind, DataRequestKind.export);
    expect(sent.userId, 'user-1');
    expect(find.text('Code sent to the registered phone'), findsOneWidget);
    expect(find.text('Waiting for code'), findsOneWidget);
  });

  testWidgets('a phone-less account shows its message in the dialog', (
    tester,
  ) async {
    answer([]);
    when(() => create(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_DSR_PHONE_MISSING')),
    );
    await pump(tester);
    await tester.tap(find.text('New request'));
    await settle(tester);
    await tester.tap(find.text('Register and send code'));
    await settle(tester);
    expect(find.textContaining('no registered phone'), findsOneWidget);
  });

  testWidgets('the code field takes digits only and verifies', (tester) async {
    answer([requestOf()]);
    when(() => verifyCode(any())).thenAnswer(
      (_) async => Right(requestOf(status: DataRequestStatus.verified)),
    );
    await pump(tester);
    await tester.tap(find.text('Enter code'));
    await settle(tester);

    await tester.enterText(find.byType(EditableText).first, '12 ab-3456');
    await settle(tester);
    expect(find.text('123456'), findsOneWidget);
    // The field's own label follows the description in the merged node.
    expect(
      find.bySemanticsLabel(
        RegExp('^Six-digit verification code the person read back'),
      ),
      findsWidgets,
    );

    answer([requestOf(status: DataRequestStatus.verified)]);
    await tester.tap(find.text('Verify'));
    await settle(tester);
    final sent =
        verify(() => verifyCode.call(captureAny())).captured.single
            as VerifyDataRequestParams;
    expect(sent.code, '123456');
    expect(find.text('The request is verified'), findsOneWidget);
    expect(find.text('Ready to run'), findsOneWidget);
  });

  testWidgets('a wrong code stays in the dialog with its message', (
    tester,
  ) async {
    answer([requestOf()]);
    when(() => verifyCode(any())).thenAnswer(
      (_) async => Left(_failure(400, 'OTP_CODE_INVALID')),
    );
    await pump(tester);
    await tester.tap(find.text('Enter code'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, '000000');
    await tester.tap(find.text('Verify'));
    await settle(tester);
    expect(find.textContaining('The code is wrong'), findsOneWidget);
    expect(find.text('Enter the code'), findsOneWidget);
  });

  testWidgets('a rejected request shows no action', (tester) async {
    answer([requestOf(status: DataRequestStatus.rejected)]);
    await pump(tester);
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.textContaining('can never be executed'), findsOneWidget);
    expect(find.text('Enter code'), findsNothing);
    expect(find.text('Export data'), findsNothing);
  });

  testWidgets('runs an export and shows its due date', (tester) async {
    answer([requestOf(status: DataRequestStatus.verified)]);
    when(() => execute(any())).thenAnswer(
      (_) async => Right(
        requestOf(status: DataRequestStatus.executed, dueOn: '2026-12-15'),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Export data'));
    await settle(tester);
    expect(find.textContaining('10 working days'), findsOneWidget);

    answer([
      requestOf(status: DataRequestStatus.executed, dueOn: '2026-12-15'),
    ]);
    await tester.tap(find.text('Export data').last);
    await settle(tester);
    verify(() => execute(any())).called(1);
    expect(find.textContaining('Export started, due'), findsOneWidget);
    expect(find.textContaining('Dec 15, 2026'), findsWidgets);
  });

  testWidgets('a deletion asks first, then shows sign-in blocked', (
    tester,
  ) async {
    answer([
      requestOf(
        kind: DataRequestKind.deletion,
        status: DataRequestStatus.verified,
      ),
    ]);
    when(() => execute(any())).thenAnswer(
      (_) async => Right(
        requestOf(
          kind: DataRequestKind.deletion,
          status: DataRequestStatus.executed,
          dueOn: '2026-12-22',
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Execute deletion'));
    await settle(tester);
    expect(find.textContaining('Sign-in is blocked at once'), findsOneWidget);
    expect(find.textContaining('15 working days'), findsOneWidget);
    verifyNever(() => execute(any()));

    answer([
      requestOf(
        kind: DataRequestKind.deletion,
        status: DataRequestStatus.executed,
        dueOn: '2026-12-22',
      ),
    ]);
    await tester.tap(find.text('Execute deletion').last);
    await settle(tester);
    verify(() => execute(any())).called(1);
    expect(find.textContaining('Sign-in blocked, erasure due'), findsOneWidget);
    expect(find.textContaining('legal hold is kept'), findsWidgets);
  });

  testWidgets('support reads without any control', (tester) async {
    answer([requestOf()], canManage: false);
    await pump(tester);
    expect(find.text('Waiting for code'), findsOneWidget);
    expect(find.text('New request'), findsNothing);
    expect(find.text('Enter code'), findsNothing);
  });

  testWidgets('a moderator sees the not-available state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);
    expect(find.text('New request'), findsNothing);
    expect(find.byType(Table), findsNothing);
  });
}
