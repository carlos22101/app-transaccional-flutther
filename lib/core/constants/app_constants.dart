import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api/v1';
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
}
