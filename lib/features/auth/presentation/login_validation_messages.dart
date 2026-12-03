import '../../../core/constants/app_strings.dart';
import '../domain/validators/login_validators.dart';

/// The login rules (domain) worded for the form (LGN-01 / LGN-02).
extension UsernameErrorMessage on UsernameError {
  String get message => switch (this) {
        UsernameError.required => AppStrings.usernameRequired,
        UsernameError.length => AppStrings.usernameLength,
        UsernameError.invalidChars => AppStrings.usernameInvalidChars,
      };
}

extension PasswordErrorMessage on PasswordError {
  String get message => switch (this) {
        PasswordError.required => AppStrings.passwordRequired,
        PasswordError.tooShort => AppStrings.passwordTooShort,
      };
}

/// `TextFormField.validator`s for the login form.
abstract final class LoginFormValidators {
  static String? username(String? value) =>
      LoginValidators.username(value)?.message;

  static String? password(String? value) =>
      LoginValidators.password(value)?.message;
}
