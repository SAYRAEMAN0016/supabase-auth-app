import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_registration/utils/helpers.dart';

void main() {
  test('email validation', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('abc'), isNotNull);
    expect(Validators.email('a@b.com'), isNull);
  });
  test('password validation', () {
    expect(Validators.password('abc123'), isNotNull);
    expect(Validators.password('Test@1234'), isNull);
  });
  test('confirm password', () {
    expect(Validators.confirm('x', 'y'), isNotNull);
    expect(Validators.confirm('y', 'y'), isNull);
  });
}
