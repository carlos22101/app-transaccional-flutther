import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<String> login(String email, String password);
  Future<UserEntity> register(String name, String email, String password);
  Future<void> logout();
  bool get isLoggedIn;
  String? get token;
}
