import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository) {
    tryAutoLogin();
  }

  final AuthRepository _repository;

  AppUser? _user;
  bool _isBusy = true;
  bool _isInitializing = true;
  String? _error;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isBusy => _isBusy;
  bool get isInitializing => _isInitializing;
  String? get error => _error;

  Future<void> tryAutoLogin() async {
    _isBusy = true;
    _isInitializing = true;
    notifyListeners();
    try {
      _user = await _repository.tryAutoLogin();
    } catch (_) {
      _user = null;
    } finally {
      _isBusy = false;
      _isInitializing = false;
      notifyListeners();
    }
  }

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

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    _error = null;
    notifyListeners();
  }
}
