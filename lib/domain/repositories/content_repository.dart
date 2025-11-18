import '../entities/category_entity.dart';
import '../entities/stream_entity.dart';

abstract class ContentRepository {
  // Sincronização
  Future<void> syncServer(int serverId);
  
  // Categorias
  Future<List<CategoryEntity>> getCategories(int serverId, String type);
  
  // Live Streams
  Future<List<LiveStreamEntity>> getLiveStreams({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  });
  
  // VOD Streams
  Future<List<VodStreamEntity>> getVodStreams({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  });
  
  // Series
  Future<List<SeriesEntity>> getSeries({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  });
  
  Future<Map<String, dynamic>?> getSeriesInfo(int serverId, String seriesId);
  
  // Estatísticas
  Future<Map<String, int>> getServerStats(int serverId);
}

