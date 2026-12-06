import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the stop-word list link is hidden until an opener is registered', () {
    final registry = AdminRouteRegistry();
    const contract = AdminStopWordsRouteContract();
    expect(contract, const AdminStopWordsRouteContract());
    expect(registry.canOpen(contract), isFalse);
    registry.register<AdminStopWordsRouteContract>((_) {});
    expect(registry.canOpen(contract), isTrue);
  });
}
