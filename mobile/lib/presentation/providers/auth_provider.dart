import 'package:flutter/foundation.dart';

import '../../domain/repositories/auth_repository.dart';

/// State management sesi pengguna (login, registrasi, profil, logout).
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  Map<String, String>? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, String>? get profile => _profile;
  bool get isLoggedIn => _profile != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadSavedProfile() async {
    _profile = await _repository.getSavedProfile();
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _repository.login(username, password);
    final ok = res['success'] == true;
    if (ok) {
      _profile = await _repository.getSavedProfile();
    } else {
      _errorMessage = res['message']?.toString() ?? 'Login gagal';
    }

    _isLoading = false;
    notifyListeners();
    return ok;
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _repository.register(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    );
    final ok = res['success'] == true;
    if (ok) {
      _profile = await _repository.getSavedProfile();
    } else {
      _errorMessage = res['message']?.toString() ?? 'Registrasi gagal';
    }

    _isLoading = false;
    notifyListeners();
    return ok;
  }

  Future<void> refreshProfile() async {
    _profile = await _repository.getSavedProfile();
    notifyListeners();
    final remote = await _repository.refreshProfile();
    if (remote != null) {
      _profile = await _repository.getSavedProfile();
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    _profile = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
