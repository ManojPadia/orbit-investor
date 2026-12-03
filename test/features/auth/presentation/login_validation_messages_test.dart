import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investor/features/auth/domain/validators/login_validators.dart';
import 'package:orbit_investor/features/auth/presentation/login_validation_messages.dart';

void main() {
  group('username (LGN-01)', () {
    test('is required', () {
      expect(LoginFormValidators.username(''), 'Please enter your username');
      expect(LoginFormValidators.username('   '), 'Please enter your username');
      expect(LoginFormValidators.username(null), 'Please enter your username');
    });

    test('must be 4–30 characters after trimming', () {
      expect(
        LoginFormValidators.username('abc'),
        'Username must be 4–30 characters',
      );
      expect(
        LoginFormValidators.username('  abc  '),
        'Username must be 4–30 characters',
      );
      expect(
        LoginFormValidators.username('a' * 31),
        'Username must be 4–30 characters',
      );
      expect(LoginFormValidators.username('a' * 30), isNull);
      expect(LoginFormValidators.username('abcd'), isNull);
    });

    test('allows only letters, digits, dot and underscore', () {
      const msg = 'Username can contain only letters, numbers, . and _';
      expect(LoginFormValidators.username('demo-investor'), msg);
      expect(LoginFormValidators.username('demo investor'), msg);
      expect(LoginFormValidators.username("x'; DROP--"), msg);
      expect(LoginFormValidators.username('demo.investor_1'), isNull);
    });

    test('surrounding spaces are trimmed', () {
      expect(LoginFormValidators.username('  demo.investor  '), isNull);
      expect(
        LoginValidators.sanitizeUsername('  demo.investor '),
        'demo.investor',
      );
    });
  });

  group('password (LGN-02)', () {
    test('is required', () {
      expect(LoginFormValidators.password(''), 'Please enter your password');
    });

    test('needs at least 8 characters', () {
      expect(
        LoginFormValidators.password('Demo@12'),
        'Password must be at least 8 characters',
      );
      expect(LoginFormValidators.password('Demo@1234'), isNull);
    });
  });
}
