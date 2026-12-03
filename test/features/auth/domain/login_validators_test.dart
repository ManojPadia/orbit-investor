import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/auth/domain/validators/login_validators.dart';

/// The rules themselves; their wording is tested in presentation.
void main() {
  test('username rules (LGN-01)', () {
    expect(LoginValidators.username(null), UsernameError.required);
    expect(LoginValidators.username('   '), UsernameError.required);
    expect(LoginValidators.username('abc'), UsernameError.length);
    expect(LoginValidators.username('a' * 31), UsernameError.length);
    expect(
      LoginValidators.username('demo-investor'),
      UsernameError.invalidChars,
    );
    expect(LoginValidators.username('  demo.investor_1 '), isNull);
  });

  test('password rules (LGN-02)', () {
    expect(LoginValidators.password(''), PasswordError.required);
    expect(LoginValidators.password('Demo@12'), PasswordError.tooShort);
    expect(LoginValidators.password('Demo@1234'), isNull);
  });

  test('isValid needs both fields to pass', () {
    expect(
      LoginValidators.isValid(username: 'demo.investor', password: 'Demo@1234'),
      isTrue,
    );
    expect(
      LoginValidators.isValid(username: 'demo.investor', password: 'short'),
      isFalse,
    );
    expect(
      LoginValidators.isValid(username: 'ab', password: 'Demo@1234'),
      isFalse,
    );
  });
}
