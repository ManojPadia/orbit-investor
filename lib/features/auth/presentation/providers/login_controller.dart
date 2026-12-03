import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/failures.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../di.dart';
import '../../domain/usecases/login.dart';
import '../../domain/validators/login_validators.dart';
import 'session_controller.dart';

class LoginState {
  const LoginState({
    this.isSubmitting = false,
    this.errorMessage,
    this.obscurePassword = true,
  });

  final bool isSubmitting;

  /// User-friendly error for the banner; never raw exception text.
  final String? errorMessage;

  /// The password is hidden by default (LGN-03).
  final bool obscurePassword;

  LoginState copyWith({
    bool? isSubmitting,
    String? Function()? errorMessage,
    bool? obscurePassword,
  }) =>
      LoginState(
        isSubmitting: isSubmitting ?? this.isSubmitting,
        errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
        obscurePassword: obscurePassword ?? this.obscurePassword,
      );
}

enum LoginOutcome { success, invalidCredentials, failed, ignored }

/// Login form logic. The screen only renders [LoginState] and forwards input.
class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// Submits credentials. Returns [LoginOutcome.ignored] if a request is
  /// already in flight, so double taps never send duplicate requests.
  Future<LoginOutcome> submit({
    required String username,
    required String password,
  }) async {
    if (state.isSubmitting) return LoginOutcome.ignored;

    // Validate again here: the controller never trusts the widget. Invalid
    // input is ignored quietly; the form already shows why.
    if (!LoginValidators.isValid(
      username: LoginValidators.sanitizeUsername(username),
      password: password,
    )) {
      return LoginOutcome.ignored;
    }

    state = state.copyWith(isSubmitting: true, errorMessage: () => null);
    try {
      final session = await ref.read(loginProvider)(
        LoginParams(username: username, password: password),
      );
      await ref.read(sessionControllerProvider.notifier).signIn(session);
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      return LoginOutcome.success;
    } on Object catch (e) {
      // The data layer maps every error to a Failure; anything else is a
      // bug and gets the generic message.
      final error = e is Failure ? e : const UnknownFailure();
      if (ref.mounted) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: () => error.userMessage,
        );
      }
      return error is InvalidCredentialsFailure
          ? LoginOutcome.invalidCredentials
          : LoginOutcome.failed;
    }
  }

  void dismissError() {
    if (state.errorMessage != null) {
      state = state.copyWith(errorMessage: () => null);
    }
  }

  void togglePasswordVisibility() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);
}

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, LoginState>(
  LoginController.new,
);
