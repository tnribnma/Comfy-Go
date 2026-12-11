import 'package:flutter/foundation.dart';
import '../data/models/app_user.dart';
import '../data/services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  AppUser? _user;
  AuthStatus _status = AuthStatus.unknown;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  AuthStatus get status => _status;
  bool get isAuthenticated => _user != null;
  bool get busy => _busy;
  String? get error => _error;

  Future<void> restoreSession() async {
    try {
      _user = await _service.restoreSession();
      _error = null;
    } on AuthException catch (error) {
      _user = null;
      _error = error.message;
    } catch (_) {
      _user = null;
    }
    _status = _user == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _service.signIn(email: email, password: password));
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(
      () => _service.signUp(name: name, email: email, password: password),
    );
  }

  Future<bool> updateProfile({
    required String name,
    required String bio,
  }) async {
    if (_user == null) return false;

    _setBusy(true);
    try {
      _user = await _service.updateProfile(name: name, bio: bio);
      _error = null;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setBusy(true);
    try {
      await _service.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _error = null;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    _setBusy(true);
    try {
      _user = await action();
      _status = AuthStatus.authenticated;
      _error = null;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    if (_busy == value) return;
    _busy = value;
    notifyListeners();
  }
}
