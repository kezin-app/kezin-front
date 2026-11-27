import 'package:admin_api/admin_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps the token in memory until cleared', () {
    final store = StaffAccessTokenStore();
    expect(store.token, isNull);

    store.save('access-1');
    expect(store.token, 'access-1');

    store.clear();
    expect(store.token, isNull);
  });
}
