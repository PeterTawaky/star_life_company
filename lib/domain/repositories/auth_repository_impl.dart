import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:star_life_task/data/datasources/auth_remote_datasource.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<UserEntity> login(String username, String password) async {
    try {
      final user = await remoteDataSource.login(username, password);
      
      await secureStorage.write(
        key: 'access_token',
        value: user.accessToken,
      );
      
      await secureStorage.write(
        key: 'refresh_token',
        value: user.refreshToken,
      );
      
      return user;
    } catch (e) {
      rethrow;
    }
  }
}