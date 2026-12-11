/// Kontrak akses data autentikasi pengguna.
abstract class AuthRepository {
  Future<Map<String, dynamic>> login(String username, String password);

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  });

  Future<Map<String, dynamic>?> refreshProfile();

  Future<Map<String, String>?> getSavedProfile();

  Future<void> logout();
}
