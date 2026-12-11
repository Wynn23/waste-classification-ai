import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final LocalDataSource localDataSource;

  SettingsRepositoryImpl(this.localDataSource);

  @override
  Future<String> getBaseUrl() {
    return localDataSource.getBaseUrl();
  }

  @override
  Future<void> setBaseUrl(String url) {
    return localDataSource.setBaseUrl(url);
  }

  @override
  Future<String?> getToken() {
    return localDataSource.getToken();
  }

  @override
  Future<void> setToken(String? token) {
    return localDataSource.setToken(token);
  }
}
