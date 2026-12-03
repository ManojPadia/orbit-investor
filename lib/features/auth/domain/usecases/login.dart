import '../../../../core/domain/failures.dart';
import '../../../../core/domain/usecase.dart';
import '../entities/session.dart';
import '../repositories/auth_repository.dart';
import '../validators/login_validators.dart';

class LoginParams {
  const LoginParams({required this.username, required this.password});

  final String username;
  final String password;
}

/// LGN-04/05: trims the username, checks both fields against the login rules
/// and only then asks the server. The rules are enforced here as well as in
/// the form, so no caller can send input the form would have rejected.
class Login implements UseCase<Session, LoginParams> {
  const Login(this._repository);

  final AuthRepository _repository;

  @override
  Future<Session> call(LoginParams params) async {
    final username = LoginValidators.sanitizeUsername(params.username);
    if (!LoginValidators.isValid(
      username: username,
      password: params.password,
    )) {
      // Input that breaks the rules can never be a valid login.
      throw const InvalidCredentialsFailure();
    }
    return _repository.login(username: username, password: params.password);
  }
}
