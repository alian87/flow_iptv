import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/stream_entity.dart';
import '../../domain/repositories/content_repository.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  try {
    return getIt<ContentRepository>();
  } catch (e) {
    throw Exception('Erro ao inicializar repositório de conteúdo: $e');
  }
});

final liveStreamsProvider = FutureProvider.family<List<LiveStreamEntity>, ({
  int? serverId,
  int? categoryId,
  String? searchQuery,
})>((ref, params) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getLiveStreams(
      serverId: params.serverId,
      categoryId: params.categoryId,
      searchQuery: params.searchQuery,
    );
  } catch (e) {
    debugPrint('Erro ao carregar streams ao vivo: $e');
    return [];
  }
});

final vodStreamsProvider = FutureProvider.family<List<VodStreamEntity>, ({
  int? serverId,
  int? categoryId,
  String? searchQuery,
})>((ref, params) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getVodStreams(
      serverId: params.serverId,
      categoryId: params.categoryId,
      searchQuery: params.searchQuery,
    );
  } catch (e) {
    debugPrint('Erro ao carregar filmes: $e');
    return [];
  }
});

final seriesProvider = FutureProvider.family<List<SeriesEntity>, ({
  int? serverId,
  int? categoryId,
  String? searchQuery,
})>((ref, params) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getSeries(
      serverId: params.serverId,
      categoryId: params.categoryId,
      searchQuery: params.searchQuery,
    );
  } catch (e) {
    debugPrint('Erro ao carregar séries: $e');
    return [];
  }
});

final categoriesProvider = FutureProvider.family<List<CategoryEntity>, ({
  int serverId,
  String type,
})>((ref, params) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getCategories(params.serverId, params.type);
  } catch (e) {
    debugPrint('Erro ao carregar categorias: $e');
    return [];
  }
});

final serverStatsProvider = FutureProvider.family<Map<String, int>, int>((ref, serverId) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getServerStats(serverId);
  } catch (e) {
    debugPrint('Erro ao carregar estatísticas do servidor $serverId: $e');
    return {
      'liveStreams': 0,
      'vodStreams': 0,
      'series': 0,
    };
  }
});

final seriesInfoProvider = FutureProvider.family<Map<String, dynamic>?, ({
  int serverId,
  String seriesId,
})>((ref, params) async {
  try {
    final repository = ref.watch(contentRepositoryProvider);
    return await repository.getSeriesInfo(params.serverId, params.seriesId);
  } catch (e) {
    debugPrint('Erro ao carregar informações da série: $e');
    return null;
  }
});

