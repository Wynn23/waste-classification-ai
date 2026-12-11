import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final LocalDataSource localDataSource;

  AuthRepositoryImpl(this.remoteDataSource, this.localDataSource);

  @override
  Future<Map<String, dynamic>> login(String username, String password) {
    return remoteDataSource.login(username, password);
  }

  @override
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) {
    return remoteDataSource.register(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    );
  }

  @override
  Future<Map<String, dynamic>?> refreshProfile() {
    return remoteDataSource.getProfile();
  }

  @override
  Future<Map<String, String>?> getSavedProfile() {
    return localDataSource.getUserProfile();
  }

  @override
  Future<void> logout() {
    return localDataSource.clearSession();
  }
}
