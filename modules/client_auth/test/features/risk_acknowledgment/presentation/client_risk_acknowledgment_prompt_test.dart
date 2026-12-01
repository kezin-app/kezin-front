import 'package:client_auth/src/features/risk_acknowledgment/presentation/navigation/client_risk_acknowledgment_prompt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  late ClientRouteRegistry routes;
  late List<RiskAcknowledgmentRouteContract> opened;

  setUp(() {
    routes = ClientRouteRegistry();
    opened = [];
  });

  test('opens the contract and completes with the answer', () async {
    routes.register<RiskAcknowledgmentRouteContract>(opened.add);
    final prompt = ClientRiskAcknowledgmentPrompt(routes: routes);

    final answer = prompt.show(AcknowledgmentKind.participant);
    opened.single.onCompleted(true);

    expect(await answer, isTrue);
    expect(opened.single.kind, AcknowledgmentKind.participant);
  });

  test('calls made while it is open share the answer', () async {
    routes.register<RiskAcknowledgmentRouteContract>(opened.add);
    final prompt = ClientRiskAcknowledgmentPrompt(routes: routes);

    final first = prompt.show(AcknowledgmentKind.participant);
    final second = prompt.show(AcknowledgmentKind.participant);
    opened.single.onCompleted(false);

    expect(await first, isFalse);
    expect(await second, isFalse);
    expect(opened, hasLength(1));
  });

  test('without an opener the answer is false and it stays usable', () async {
    final prompt = ClientRiskAcknowledgmentPrompt(routes: routes);

    expect(await prompt.show(AcknowledgmentKind.participant), isFalse);

    routes.register<RiskAcknowledgmentRouteContract>(opened.add);
    final answer = prompt.show(AcknowledgmentKind.participant);
    opened.single.onCompleted(true);
    expect(await answer, isTrue);
  });
}
