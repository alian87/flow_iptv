import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/server_entity.dart';
import '../../domain/repositories/server_repository.dart';
import '../../domain/repositories/content_repository.dart';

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

