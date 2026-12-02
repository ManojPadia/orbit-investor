import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';

/// Login form rules (brief LGN-01 / LGN-02). Pure Dart, unit-tested.
abstract final class LoginValidators {
  static final _usernamePattern = RegExp(r'^[A-Za-z0-9._]+$');

  /// The username exactly as it is validated and sent: trimmed.
  static String sanitizeUsername(String raw) => raw.trim();

  static String? username(String? raw) {
    final value = sanitizeUsername(raw ?? '');
    if (value.isEmpty) return AppStrings.usernameRequired;
    if (value.length < AppConstants.usernameMinLength ||
        value.length > AppConstants.usernameMaxLength) {
      return AppStrings.usernameLength;
    }
    if (!_usernamePattern.hasMatch(value)) {
      return AppStrings.usernameInvalidChars;
    }
    return null;
  }

  /// Passwords are not trimmed: spaces may be part of a real password.
  static String? password(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return AppStrings.passwordRequired;
    if (value.length < AppConstants.passwordMinLength) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }
}
