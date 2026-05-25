import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource dataSource;
  final SharedPreferences prefs;

  AuthRepositoryImpl(this.dataSource, this.prefs);

  @override
  Future<String> login(String email, String password) async {
    final data = await dataSource.login(email, password);
    final token = data['token'] as String;
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setInt(AppConstants.userIdKey, data['user']['id'] as int);
    return token;
  }

  @override
  Future<UserEntity> register(String name, String email, String password) async {
    final model = await dataSource.register(name, email, password);
    return model.toEntity();
  }

  @override
  Future<void> logout() async {
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userIdKey);
  }

  @override
  bool get isLoggedIn => prefs.getString(AppConstants.tokenKey) != null;

  @override
  String? get token => prefs.getString(AppConstants.tokenKey);
}
