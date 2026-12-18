import 'dart:async';
import 'package:flutter/foundation.dart';
import 'auth_repository.dart';

enum AuthState {
  initializing,
  loading,
  signedOut,
  authenticated,
  denied,
  error,
}

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;
  AuthViewModel(this._repo) {
    _repo.changes.addListener(_onChange);
  }

  AuthState _state = AuthState.initializing;
  AuthState get state => _state;
  Member? _member;
  Member? get member => _member;
  String? _message;
  String? get message => _message;
  bool _busy = false;
  bool _disposed = false;
  bool _logoutPending = false;
  String? _identity;

  void _onChange() {
    if (_disposed || _busy || _identity == _repo.identity) return;
    if (_repo.identity == null) {
      _show(AuthState.signedOut, 'Session expired. Sign in again.');
    } else {
      unawaited(_run(() async {}));
    }
  }

  void _show(AuthState state, [String? message, Member? member]) {
    if (_disposed) return;
    _identity = _repo.identity;
    _member = member;
    _message = message;
    _state = state;
    notifyListeners();
  }

  Future<void> initialize() => _run(_repo.restore);
  Future<void> retry() => _logoutPending ? signOut() : initialize();
  Future<void> signIn(String email, String password) =>
      _run(() => _repo.signIn(email.trim(), password));
  Future<void> signOut() => _run(_repo.signOut, logout: true);

  Future<void> _run(
    Future<void> Function() action, {
    bool logout = false,
  }) async {
    if (_busy || _disposed) return;
    _busy = true;
    _logoutPending = logout;
    _show(AuthState.loading);
    try {
      await action();
      if (_disposed) return;
      if (logout || _repo.identity == null) {
        _logoutPending = false;
        _show(AuthState.signedOut);
        return;
      }
      final id = _repo.identity;
      final member = await _repo.currentMember();
      if (id != _repo.identity) throw AuthFailure.expired;
      _show(AuthState.authenticated, null, member);
    } on AuthFailure catch (failure) {
      switch (failure) {
        case AuthFailure.credentials:
          _show(AuthState.signedOut, 'Incorrect email or password.');
        case AuthFailure.throttled:
          _show(AuthState.signedOut, 'Too many attempts. Try again later.');
        case AuthFailure.expired:
          _show(AuthState.signedOut, 'Session expired. Sign in again.');
        case AuthFailure.denied:
          _show(AuthState.denied, 'You do not have access to this workspace.');
        case AuthFailure.logout:
          _show(
            AuthState.error,
            'Server sign-out was not confirmed. Retry sign-out.',
          );
        case AuthFailure.unavailable:
          _show(AuthState.error, 'Cannot verify your session. Try again.');
      }
    } catch (_) {
      _show(
        AuthState.error,
        logout
            ? 'Could not confirm sign-out.'
            : 'Connection unavailable. Try again.',
      );
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.changes.removeListener(_onChange);
    super.dispose();
  }
}
