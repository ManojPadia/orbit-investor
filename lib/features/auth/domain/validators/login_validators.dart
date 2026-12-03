import '../../../../core/constants/app_constants.dart';

/// Why a username is rejected (LGN-01).
enum UsernameError { required, length, invalidChars }

/// Why a password is rejected (LGN-02).
enum PasswordError { required, tooShort }

/// Login form rules. Pure Dart: they say *what* is wrong; presentation
/// chooses the wording.
abstract final class LoginValidators {
  static final _usernamePattern = RegExp(r'^[A-Za-z0-9._]+$');

  /// The username exactly as it is validated and sent: trimmed.
  static String sanitizeUsername(String raw) => raw.trim();

  static UsernameError? username(String? raw) {
    final value = sanitizeUsername(raw ?? '');
    if (value.isEmpty) return UsernameError.required;
    if (value.length < AppConstants.usernameMinLength ||
        value.length > AppConstants.usernameMaxLength) {
      return UsernameError.length;
    }
    if (!_usernamePattern.hasMatch(value)) return UsernameError.invalidChars;
    return null;
  }

  /// Passwords are not trimmed: spaces may be part of a real password.
  static PasswordError? password(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return PasswordError.required;
    if (value.length < AppConstants.passwordMinLength) {
      return PasswordError.tooShort;
    }
    return null;
  }

  /// Both fields pass. [username] must already be sanitised.
  static bool isValid({required String username, required String password}) =>
      LoginValidators.username(username) == null &&
      LoginValidators.password(password) == null;
}
