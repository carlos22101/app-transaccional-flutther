import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});
}

class LoginUseCase implements UseCase<String, LoginParams> {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  @override
  Future<String> call(LoginParams params) =>
      repository.login(params.email, params.password);
}
