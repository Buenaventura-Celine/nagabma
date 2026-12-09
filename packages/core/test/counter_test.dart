import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('starts at zero and increments', () {
    const c = Counter();
    expect(c.value, 0);
    expect(c.increment().value, 1);
  });
}
