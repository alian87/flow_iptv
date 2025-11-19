import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/server_entity.dart';
import '../../domain/repositories/server_repository.dart';
import '../../domain/repositories/content_repository.dart';
import 'content_providers.dart';

final serverRepositoryProvider = Provider<ServerRepository>((ref) {
  try {
    return getIt<ServerRepository>();
  } catch (e) {
    throw Exception('Erro ao inicializar repositório de servidores: $e');
  }
});

final serverListProvider = FutureProvider<List<ServerEntity>>((ref) async {
  try {
    final repository = ref.watch(serverRepositoryProvider);
    return await repository.getAllServers();
  } catch (e, stackTrace) {
    debugPrint('Erro ao carregar servidores: $e');
    debugPrint('Stack trace: $stackTrace');
    // Retorna lista vazia em caso de erro para não travar o app
    return [];
  }
});

final serverDetailProvider = FutureProvider.family<ServerEntity?, int>((ref, id) async {
  try {
    final repository = ref.watch(serverRepositoryProvider);
    return await repository.getServerById(id);
  } catch (e) {
    debugPrint('Erro ao carregar servidor $id: $e');
    return null;
  }
});

class SyncServerNotifier extends StateNotifier<AsyncValue<void>> {
  final ContentRepository _contentRepository;

  SyncServerNotifier(this._contentRepository)
      : super(const AsyncValue.data(null));

  Future<void> syncServer(int serverId) async {
    state = const AsyncValue.loading();
    try {
      await _contentRepository.syncServer(serverId);
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final syncServerProvider =
    StateNotifierProvider<SyncServerNotifier, AsyncValue<void>>((ref) {
  try {
    return SyncServerNotifier(
      getIt<ContentRepository>(),
    );
  } catch (e) {
    throw Exception('Erro ao inicializar sincronização: $e');
  }
});

class TestServerNotifier extends StateNotifier<AsyncValue<bool>> {
  final ServerRepository _repository;

  TestServerNotifier(this._repository) : super(const AsyncValue.data(false));

  Future<void> testServer(ServerEntity server) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.testServer(server);
      state = AsyncValue.data(result);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final testServerProvider =
    StateNotifierProvider<TestServerNotifier, AsyncValue<bool>>((ref) {
  return TestServerNotifier(ref.watch(serverRepositoryProvider));
});

// Provider para testar todos os servidores
class TestAllServersNotifier extends StateNotifier<AsyncValue<Map<int, bool>>> {
  final ServerRepository _repository;

  TestAllServersNotifier(this._repository)
      : super(const AsyncValue.data({}));

  Future<void> testAllServers(List<ServerEntity> servers) async {
    state = const AsyncValue.loading();
    final results = <int, bool>{};

    try {
      // Processar um servidor por vez para evitar travar o aparelho
      for (final server in servers) {
        if (server.id == null) continue;

        try {
          final result = await _repository.testServer(server);
          results[server.id!] = result;
          
          // Pequeno delay entre testes para não sobrecarregar
          await Future.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          debugPrint('Erro ao testar servidor ${server.id}: $e');
          results[server.id!] = false;
        }
      }

      state = AsyncValue.data(results);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final testAllServersProvider =
    StateNotifierProvider<TestAllServersNotifier, AsyncValue<Map<int, bool>>>(
        (ref) {
      return TestAllServersNotifier(ref.watch(serverRepositoryProvider));
    });

// Provider para sincronizar todos os servidores
class SyncAllServersNotifier extends StateNotifier<AsyncValue<Map<int, bool>>> {
  final ContentRepository _contentRepository;
  final Ref _ref;

  SyncAllServersNotifier(this._contentRepository, this._ref)
      : super(const AsyncValue.data({}));

  Future<void> syncAllServers(List<ServerEntity> servers) async {
    state = const AsyncValue.loading();
    final results = <int, bool>{};

    try {
      // Processar um servidor por vez para evitar travar o aparelho
      for (final server in servers) {
        if (server.id == null) continue;

        try {
          await _contentRepository.syncServer(server.id!);
          results[server.id!] = true;
          
          // Invalidar stats do servidor sincronizado imediatamente
          _ref.invalidate(serverStatsProvider(server.id!));
          
          // Pequeno delay entre sincronizações para não sobrecarregar
          await Future.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          debugPrint('Erro ao sincronizar servidor ${server.id}: $e');
          results[server.id!] = false;
        }
      }

      // Invalidar lista de servidores após todas as sincronizações
      _ref.invalidate(serverListProvider);

      state = AsyncValue.data(results);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final syncAllServersProvider =
    StateNotifierProvider<SyncAllServersNotifier, AsyncValue<Map<int, bool>>>(
        (ref) {
      return SyncAllServersNotifier(getIt<ContentRepository>(), ref);
    });

