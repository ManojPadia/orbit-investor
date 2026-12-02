/// Login form rules (brief LGN-01 / LGN-02). Pure Dart, unit-tested.
abstract final class LoginValidators {
  static const usernameMin = 4;
  static const usernameMax = 30;
  static const passwordMin = 8;

  /// Hard caps on what the fields accept at all, so malformed or huge input
  /// never reaches the API or storage. Larger than the validation limits, so
  /// the user still sees the "4–30 characters" message.
  static const usernameInputCap = 64;
  static const passwordInputCap = 128;

  static final _usernamePattern = RegExp(r'^[A-Za-z0-9._]+$');

  /// The username exactly as it is validated and sent: trimmed.
  static String sanitizeUsername(String raw) => raw.trim();

  static String? username(String? raw) {
    final value = sanitizeUsername(raw ?? '');
    if (value.isEmpty) return 'Please enter your username';
    if (value.length < usernameMin || value.length > usernameMax) {
      return 'Username must be 4–30 characters';
    }
    if (!_usernamePattern.hasMatch(value)) {
      return 'Username can contain only letters, numbers, . and _';
    }
    return null;
  }

  /// Passwords are not trimmed: spaces may be part of a real password.
  static String? password(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return 'Please enter your password';
    if (value.length < passwordMin) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }
}
