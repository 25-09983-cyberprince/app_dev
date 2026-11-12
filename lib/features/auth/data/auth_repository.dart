import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../models/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signIn(String username, String password);
  Future<AppUser?> tryAutoLogin();
  Future<void> signOut();
}

/// Real login against the backend (POST /auth/login).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  static const _keyToken = 'auth_token';
  static const _keyUser = 'auth_user';

  @override
  Future<AppUser> signIn(String username, String password) async {
    final data = await _api.post('/auth/login', {
      'username': username,
      'password': password,
    }) as Map<String, dynamic>;
    final token = data['token'] as String;
    final userMap = data['user'] as Map<String, dynamic>;
    final user = AppUser.fromJson(userMap);

    _api.token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));

    return user;
  }

  @override
  Future<AppUser?> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    final userJson = prefs.getString(_keyUser);

    if (token != null && userJson != null) {
      try {
        _api.token = token;
        return AppUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      } catch (_) {
        await signOut();
      }
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    _api.token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
  }
}
