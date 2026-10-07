import '../../../core/network/api_client.dart';
import '../models/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signIn(String username, String password);
  void signOut();
}

/// Real login against the backend (POST /auth/login).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AppUser> signIn(String username, String password) async {
    final data = await _api.post('/auth/login', {
      'username': username,
      'password': password,
    }) as Map<String, dynamic>;
    _api.token = data['token'] as String;
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  void signOut() => _api.token = null;
}
