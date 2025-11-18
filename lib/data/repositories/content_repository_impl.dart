import 'package:drift/drift.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/stream_entity.dart';
import '../../domain/repositories/content_repository.dart';
import '../datasources/local/app_database.dart';
import '../datasources/remote/xtream_api_service.dart';

class ContentRepositoryImpl implements ContentRepository {
  final AppDatabase _database;
  final XtreamApiService _apiService;

  ContentRepositoryImpl(this._database, this._apiService);

  @override
  Future<void> syncServer(int serverId) async {
    final server = await (_database.select(_database.servers)
          ..where((s) => s.id.equals(serverId)))
        .getSingleOrNull();
    
    if (server == null) throw Exception('Server not found');

    // Limpar dados antigos do servidor
    await (_database.delete(_database.categories)
          ..where((c) => c.serverId.equals(serverId)))
        .go();
    await (_database.delete(_database.liveStreams)
          ..where((s) => s.serverId.equals(serverId)))
        .go();
    await (_database.delete(_database.vodStreams)
          ..where((s) => s.serverId.equals(serverId)))
        .go();
    await (_database.delete(_database.series)
          ..where((s) => s.serverId.equals(serverId)))
        .go();

    // Sincronizar categorias e conteúdos
    await _syncCategories(serverId, server.baseUrl, server.username, server.password);
    await _syncLiveStreams(serverId, server.baseUrl, server.username, server.password);
    await _syncVodStreams(serverId, server.baseUrl, server.username, server.password);
    await _syncSeries(serverId, server.baseUrl, server.username, server.password);

    // Atualizar última sincronização
    await (_database.update(_database.servers)
          ..where((s) => s.id.equals(serverId)))
        .write(ServersCompanion(lastSync: Value(DateTime.now())));
  }

  Future<void> _syncCategories(
    int serverId,
    String baseUrl,
    String username,
    String password,
  ) async {
    final liveCategories = await _apiService.getLiveCategories(baseUrl, username, password);
    final vodCategories = await _apiService.getVodCategories(baseUrl, username, password);
    final seriesCategories = await _apiService.getSeriesCategories(baseUrl, username, password);

    // Preparar todos os registros para inserção em batch
    final categoriesToInsert = <CategoriesCompanion>[];

    for (final cat in liveCategories) {
      categoriesToInsert.add(
        CategoriesCompanion.insert(
          serverId: serverId,
          categoryId: cat['category_id'].toString(),
          categoryName: cat['category_name'] ?? '',
          type: 'live',
        ),
      );
    }

    for (final cat in vodCategories) {
      categoriesToInsert.add(
        CategoriesCompanion.insert(
          serverId: serverId,
          categoryId: cat['category_id'].toString(),
          categoryName: cat['category_name'] ?? '',
          type: 'vod',
        ),
      );
    }

    for (final cat in seriesCategories) {
      categoriesToInsert.add(
        CategoriesCompanion.insert(
          serverId: serverId,
          categoryId: cat['category_id'].toString(),
          categoryName: cat['category_name'] ?? '',
          type: 'series',
        ),
      );
    }

    // Inserir em batch usando transação
    if (categoriesToInsert.isNotEmpty) {
      await _database.batch((batch) {
        for (final category in categoriesToInsert) {
          batch.insert(_database.categories, category);
        }
      });
    }
  }

  Future<void> _syncLiveStreams(
    int serverId,
    String baseUrl,
    String username,
    String password,
  ) async {
    final streams = await _apiService.getLiveStreams(baseUrl, username, password);
    
    // Obter mapeamento de category_id para id local
    final categories = await (_database.select(_database.categories)
          ..where((c) => c.serverId.equals(serverId) & c.type.equals('live')))
        .get();
    final categoryMap = {for (var c in categories) c.categoryId: c.id};

    // Preparar registros para inserção em batch
    final streamsToInsert = <LiveStreamsCompanion>[];
    const chunkSize = 500; // Processar em chunks de 500

    for (final stream in streams) {
      final categoryId = stream['category_id']?.toString();
      final localCategoryId = categoryId != null ? categoryMap[categoryId] : null;
      
      if (localCategoryId != null) {
        streamsToInsert.add(
          LiveStreamsCompanion.insert(
            serverId: serverId,
            categoryId: localCategoryId,
            streamId: stream['stream_id'].toString(),
            name: stream['name'] ?? '',
            streamIcon: Value(stream['stream_icon']?.toString()),
            epgChannelId: Value(stream['epg_channel_id']?.toString()),
            added: Value(stream['added']?.toString()),
          ),
        );

        // Inserir em chunks para não bloquear a UI
        if (streamsToInsert.length >= chunkSize) {
          await _database.batch((batch) {
            for (final stream in streamsToInsert) {
              batch.insert(_database.liveStreams, stream);
            }
          });
          streamsToInsert.clear();
          // Dar yield para a UI thread
          await Future.delayed(const Duration(milliseconds: 10));
        }
      }
    }

    // Inserir os registros restantes
    if (streamsToInsert.isNotEmpty) {
      await _database.batch((batch) {
        for (final stream in streamsToInsert) {
          batch.insert(_database.liveStreams, stream);
        }
      });
    }
  }

  Future<void> _syncVodStreams(
    int serverId,
    String baseUrl,
    String username,
    String password,
  ) async {
    final streams = await _apiService.getVodStreams(baseUrl, username, password);
    
    final categories = await (_database.select(_database.categories)
          ..where((c) => c.serverId.equals(serverId) & c.type.equals('vod')))
        .get();
    final categoryMap = {for (var c in categories) c.categoryId: c.id};

    // Preparar registros para inserção em batch
    final streamsToInsert = <VodStreamsCompanion>[];
    const chunkSize = 500; // Processar em chunks de 500

    for (final stream in streams) {
      final categoryId = stream['category_id']?.toString();
      final localCategoryId = categoryId != null ? categoryMap[categoryId] : null;
      
      if (localCategoryId != null) {
        streamsToInsert.add(
          VodStreamsCompanion.insert(
            serverId: serverId,
            categoryId: localCategoryId,
            streamId: stream['stream_id'].toString(),
            name: stream['name'] ?? '',
            streamIcon: Value(stream['stream_icon']?.toString()),
            containerExtension: Value(stream['container_extension']?.toString()),
            rating: Value(stream['rating']?.toString()),
            year: Value(stream['releaseDate']?.toString()),
            duration: Value(stream['duration']?.toString()),
          ),
        );

        // Inserir em chunks para não bloquear a UI
        if (streamsToInsert.length >= chunkSize) {
          await _database.batch((batch) {
            for (final stream in streamsToInsert) {
              batch.insert(_database.vodStreams, stream);
            }
          });
          streamsToInsert.clear();
          // Dar yield para a UI thread
          await Future.delayed(const Duration(milliseconds: 10));
        }
      }
    }

    // Inserir os registros restantes
    if (streamsToInsert.isNotEmpty) {
      await _database.batch((batch) {
        for (final stream in streamsToInsert) {
          batch.insert(_database.vodStreams, stream);
        }
      });
    }
  }

  Future<void> _syncSeries(
    int serverId,
    String baseUrl,
    String username,
    String password,
  ) async {
    final seriesList = await _apiService.getSeries(baseUrl, username, password);
    
    final categories = await (_database.select(_database.categories)
          ..where((c) => c.serverId.equals(serverId) & c.type.equals('series')))
        .get();
    final categoryMap = {for (var c in categories) c.categoryId: c.id};

    // Preparar registros para inserção em batch
    final seriesToInsert = <SeriesCompanion>[];
    const chunkSize = 500; // Processar em chunks de 500

    for (final series in seriesList) {
      final categoryId = series['category_id']?.toString();
      final localCategoryId = categoryId != null ? categoryMap[categoryId] : null;
      
      if (localCategoryId != null) {
        seriesToInsert.add(
          SeriesCompanion.insert(
            serverId: serverId,
            categoryId: localCategoryId,
            seriesId: series['series_id'].toString(),
            name: series['name'] ?? '',
            cover: Value(series['cover']?.toString()),
            plot: Value(series['plot']?.toString()),
            cast: Value(series['cast']?.toString()),
            releaseDate: Value(series['releaseDate']?.toString()),
            rating: Value(series['rating']?.toString()),
          ),
        );

        // Inserir em chunks para não bloquear a UI
        if (seriesToInsert.length >= chunkSize) {
          await _database.batch((batch) {
            for (final series in seriesToInsert) {
              batch.insert(_database.series, series);
            }
          });
          seriesToInsert.clear();
          // Dar yield para a UI thread
          await Future.delayed(const Duration(milliseconds: 10));
        }
      }
    }

    // Inserir os registros restantes
    if (seriesToInsert.isNotEmpty) {
      await _database.batch((batch) {
        for (final series in seriesToInsert) {
          batch.insert(_database.series, series);
        }
      });
    }
  }

  @override
  Future<List<CategoryEntity>> getCategories(int serverId, String type) async {
    final categories = await (_database.select(_database.categories)
          ..where((c) => c.serverId.equals(serverId) & c.type.equals(type)))
        .get();
    
    return categories.map((c) => CategoryEntity(
      id: c.id,
      serverId: c.serverId,
      categoryId: c.categoryId,
      categoryName: c.categoryName,
      type: c.type,
    )).toList();
  }

  @override
  Future<List<LiveStreamEntity>> getLiveStreams({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  }) async {
    var query = _database.select(_database.liveStreams);
    
    if (serverId != null) {
      query = query..where((s) => s.serverId.equals(serverId));
    }
    if (categoryId != null) {
      query = query..where((s) => s.categoryId.equals(categoryId));
    }
    
    final streams = await query.get();
    
    var result = streams.map((s) => LiveStreamEntity(
      id: s.id,
      serverId: s.serverId,
      categoryId: s.categoryId,
      streamId: s.streamId,
      name: s.name,
      streamIcon: s.streamIcon,
      epgChannelId: s.epgChannelId,
      added: s.added,
    )).toList();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final queryLower = searchQuery.toLowerCase();
      result = result.where((s) => s.name.toLowerCase().contains(queryLower)).toList();
    }
    
    return result;
  }

  @override
  Future<List<VodStreamEntity>> getVodStreams({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  }) async {
    var query = _database.select(_database.vodStreams);
    
    if (serverId != null) {
      query = query..where((s) => s.serverId.equals(serverId));
    }
    if (categoryId != null) {
      query = query..where((s) => s.categoryId.equals(categoryId));
    }
    
    final streams = await query.get();
    
    var result = streams.map((s) => VodStreamEntity(
      id: s.id,
      serverId: s.serverId,
      categoryId: s.categoryId,
      streamId: s.streamId,
      name: s.name,
      streamIcon: s.streamIcon,
      containerExtension: s.containerExtension,
      rating: s.rating,
      year: s.year,
      duration: s.duration,
    )).toList();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final queryLower = searchQuery.toLowerCase();
      result = result.where((s) => s.name.toLowerCase().contains(queryLower)).toList();
    }
    
    return result;
  }

  @override
  Future<List<SeriesEntity>> getSeries({
    int? serverId,
    int? categoryId,
    String? searchQuery,
  }) async {
    var query = _database.select(_database.series);
    
    if (serverId != null) {
      query = query..where((s) => s.serverId.equals(serverId));
    }
    if (categoryId != null) {
      query = query..where((s) => s.categoryId.equals(categoryId));
    }
    
    final seriesList = await query.get();
    
    var result = seriesList.map((s) => SeriesEntity(
      id: s.id,
      serverId: s.serverId,
      categoryId: s.categoryId,
      seriesId: s.seriesId,
      name: s.name,
      cover: s.cover,
      plot: s.plot,
      cast: s.cast,
      releaseDate: s.releaseDate,
      rating: s.rating,
    )).toList();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final queryLower = searchQuery.toLowerCase();
      result = result.where((s) => s.name.toLowerCase().contains(queryLower)).toList();
    }
    
    return result;
  }

  @override
  Future<Map<String, dynamic>?> getSeriesInfo(int serverId, String seriesId) async {
    final server = await (_database.select(_database.servers)
          ..where((s) => s.id.equals(serverId)))
        .getSingleOrNull();
    
    if (server == null) return null;
    
    return await _apiService.getSeriesInfo(
      server.baseUrl,
      server.username,
      server.password,
      seriesId,
    );
  }

  @override
  Future<Map<String, int>> getServerStats(int serverId) async {
    final liveStreams = await (_database.select(_database.liveStreams)
          ..where((s) => s.serverId.equals(serverId)))
        .get();
    
    final vodStreams = await (_database.select(_database.vodStreams)
          ..where((s) => s.serverId.equals(serverId)))
        .get();
    
    final series = await (_database.select(_database.series)
          ..where((s) => s.serverId.equals(serverId)))
        .get();
    
    return {
      'liveStreams': liveStreams.length,
      'vodStreams': vodStreams.length,
      'series': series.length,
    };
  }
}

