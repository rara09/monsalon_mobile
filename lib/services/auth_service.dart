import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';

  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, user.email);
    if (user.token != null) {
      await prefs.setString(_tokenKey, user.token!);
      ApiService.setToken(user.token);
    }
  }

  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_userKey);
    final token = prefs.getString(_tokenKey);

    if (email != null && token != null) {
      ApiService.setToken(token);
      return User(email: email, token: token);
    }
    return null;
  }

  static Future<bool> isAuthenticated() async {
    final user = await getCurrentUser();
    return user != null && user.token != null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
    ApiService.setToken(null);
  }
}

