import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/auth/domain/login_validators.dart';

void main() {
  group('username (LGN-01)', () {
    test('is required', () {
      expect(LoginValidators.username(''), 'Please enter your username');
      expect(LoginValidators.username('   '), 'Please enter your username');
      expect(LoginValidators.username(null), 'Please enter your username');
    });

    test('must be 4–30 characters after trimming', () {
      expect(LoginValidators.username('abc'), 'Username must be 4–30 characters');
      expect(LoginValidators.username('  abc  '), 'Username must be 4–30 characters');
      expect(LoginValidators.username('a' * 31), 'Username must be 4–30 characters');
      expect(LoginValidators.username('a' * 30), isNull);
      expect(LoginValidators.username('abcd'), isNull);
    });

    test('allows only letters, digits, dot and underscore', () {
      const msg = 'Username can contain only letters, numbers, . and _';
      expect(LoginValidators.username('demo-investor'), msg);
      expect(LoginValidators.username('demo investor'), msg);
      expect(LoginValidators.username("x'; DROP--"), msg);
      expect(LoginValidators.username('demo.investor_1'), isNull);
    });

    test('surrounding spaces are trimmed', () {
      expect(LoginValidators.username('  demo.investor  '), isNull);
      expect(LoginValidators.sanitizeUsername('  demo.investor '), 'demo.investor');
    });
  });

  group('password (LGN-02)', () {
    test('is required', () {
      expect(LoginValidators.password(''), 'Please enter your password');
    });

    test('needs at least 8 characters', () {
      expect(LoginValidators.password('Demo@12'), 'Password must be at least 8 characters');
      expect(LoginValidators.password('Demo@1234'), isNull);
    });
  });
}
