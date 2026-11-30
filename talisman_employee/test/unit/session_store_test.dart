import 'package:employee/core/storage/session_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session store returns an empty snapshot when plugins are missing',
      () async {
    final store = SessionStore();
    final snapshot = await store.read().timeout(const Duration(seconds: 5));
    expect(snapshot.isValid, isFalse);
    expect(snapshot.token, isNull);
  });
}
