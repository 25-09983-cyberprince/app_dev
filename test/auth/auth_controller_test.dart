import 'package:app_dev_project/core/network/api_client.dart';
import 'package:app_dev_project/features/auth/controllers/auth_controller.dart';
import 'package:app_dev_project/features/auth/data/auth_repository.dart';
import 'package:app_dev_project/features/auth/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test double: accepts exactly one account, like a real server would.
class FakeAuthRepository implements AuthRepository {
  @override
  Future<AppUser> signIn(String username, String password) async {
    if (username == 'admin' && password == 'secret') {
      return const AppUser(id: '1', name: 'Admin', role: UserRole.admin);
    }
    throw const ApiException('Invalid username or password.', statusCode: 401);
  }

  @override
  Future<AppUser?> tryAutoLogin() async => null;

  @override
  Future<void> signOut() async {}
}

void main() {
  test('empty fields are rejected without calling the server', () async {
    final auth = AuthController(FakeAuthRepository());
    expect(await auth.signIn('', 'pw'), isFalse);
    expect(await auth.signIn('user', ''), isFalse);
    expect(auth.isLoggedIn, isFalse);
    expect(auth.error, isNotNull);
  });

  test('wrong credentials show the server message and stay signed out', () async {
    final auth = AuthController(FakeAuthRepository());
    expect(await auth.signIn('admin', 'wrong'), isFalse);
    expect(auth.isLoggedIn, isFalse);
    expect(auth.error, 'Invalid username or password.');
  });

  test('valid credentials sign in with the role from the server', () async {
    final auth = AuthController(FakeAuthRepository());
    expect(await auth.signIn('admin', 'secret'), isTrue);
    expect(auth.user?.role, UserRole.admin);
    auth.signOut();
    expect(auth.isLoggedIn, isFalse);
  });

  test('AppUser.fromJson reads backend payload', () {
    final user = AppUser.fromJson({'id': 7, 'name': 'Mrs. Santos', 'role': 'faculty'});
    expect(user.id, '7');
    expect(user.role, UserRole.faculty);
  });
}
