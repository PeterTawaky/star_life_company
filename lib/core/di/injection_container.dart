import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  final Map<Type, dynamic> _services = {};

  T get<T>() {
    final service = _services[T];
    if (service == null) {
      throw Exception('Service of type $T is not registered');
    }
    return service as T;
  }

  void registerSingleton<T>(T service) {
    _services[T] = service;
  }

  void registerFactory<T>(T Function() factory) {
    _services[T] = factory;
  }
}

final serviceLocator = ServiceLocator();

Future<void> setupDependencies() async {
  final dio = Dio(BaseOptions(
    baseUrl: 'https://dummyjson.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  const secureStorage = FlutterSecureStorage();

  serviceLocator.registerSingleton<Dio>(dio);
  serviceLocator.registerSingleton<FlutterSecureStorage>(secureStorage);

  serviceLocator.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(dio: serviceLocator.get<Dio>()),
  );

  serviceLocator.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDataSource: serviceLocator.get<AuthRemoteDataSource>(),
      // secureStorage: serviceLocator.get<FlutterSecureStorage>(),
    ),
  );

  serviceLocator.registerSingleton<LoginUseCase>(
    LoginUseCase(repository: serviceLocator.get<AuthRepository>()),
  );
}