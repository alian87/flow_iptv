import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/foundation.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/remote/xtream_api_service.dart';
import '../../data/repositories/server_repository_impl.dart';
import '../../data/repositories/content_repository_impl.dart';
import '../../domain/repositories/server_repository.dart';
import '../../domain/repositories/content_repository.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  debugPrint('Iniciando setup de dependências...');
  
  // Database - LazyDatabase só inicializa quando necessário
  // Usa factory para garantir que seja criado apenas quando necessário
  getIt.registerLazySingleton<AppDatabase>(() {
    try {
      debugPrint('Criando instância do AppDatabase...');
      final db = AppDatabase();
      debugPrint('AppDatabase criado com sucesso');
      return db;
    } catch (e, stackTrace) {
      debugPrint('ERRO ao criar AppDatabase: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('Erro ao inicializar banco de dados: $e');
    }
  });
  
  debugPrint('Registrando Dio...');

  // Dio
  getIt.registerLazySingleton<Dio>(() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
    ),
  ));

  // API Service
  getIt.registerLazySingleton<XtreamApiService>(
    () => XtreamApiService(getIt<Dio>()),
  );

  // Repositories
  getIt.registerLazySingleton<ServerRepository>(
    () => ServerRepositoryImpl(
      getIt<AppDatabase>(),
      getIt<XtreamApiService>(),
    ),
  );

  getIt.registerLazySingleton<ContentRepository>(
    () => ContentRepositoryImpl(
      getIt<AppDatabase>(),
      getIt<XtreamApiService>(),
    ),
  );
  
  debugPrint('Setup de dependências concluído com sucesso');
}

