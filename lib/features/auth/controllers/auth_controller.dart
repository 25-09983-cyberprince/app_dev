import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isBusy = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isBusy => _isBusy;
  String? get error => _error;

  /// Returns true on success. On failure, [error] holds a message to show.
  Future<bool> signIn(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      _error = 'Please enter your Faculty ID and password.';
      notifyListeners();
      return false;
    }
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.signIn(username.trim(), password);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void signOut() {
    _repository.signOut();
    _user = null;
    _error = null;
    notifyListeners();
  }
}
