import 'package:dio/dio.dart';

class XtreamApiService {
  final Dio _dio;

  XtreamApiService(this._dio);

  /// Testa se o servidor está online e as credenciais são válidas
  Future<bool> testServer(String baseUrl, String username, String password) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      return response.statusCode == 200 && response.data != null;
    } catch (e) {
      return false;
    }
  }

  /// Autentica e retorna informações do usuário
  Future<Map<String, dynamic>?> authenticate(
    String baseUrl,
    String username,
    String password,
  ) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
        },
      );
      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Obtém categorias de streams ao vivo
  Future<List<Map<String, dynamic>>> getLiveCategories(
    String baseUrl,
    String username,
    String password,
  ) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
          'action': 'get_live_categories',
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém categorias de VOD
  Future<List<Map<String, dynamic>>> getVodCategories(
    String baseUrl,
    String username,
    String password,
  ) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
          'action': 'get_vod_categories',
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém categorias de séries
  Future<List<Map<String, dynamic>>> getSeriesCategories(
    String baseUrl,
    String username,
    String password,
  ) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
          'action': 'get_series_categories',
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém todos os streams ao vivo
  Future<List<Map<String, dynamic>>> getLiveStreams(
    String baseUrl,
    String username,
    String password, {
    String? categoryId,
  }) async {
    try {
      final queryParams = {
        'username': username,
        'password': password,
        'action': 'get_live_streams',
      };
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }

      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: queryParams,
        options: Options(
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém todos os VODs
  Future<List<Map<String, dynamic>>> getVodStreams(
    String baseUrl,
    String username,
    String password, {
    String? categoryId,
  }) async {
    try {
      final queryParams = {
        'username': username,
        'password': password,
        'action': 'get_vod_streams',
      };
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }

      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: queryParams,
        options: Options(
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém todas as séries
  Future<List<Map<String, dynamic>>> getSeries(
    String baseUrl,
    String username,
    String password, {
    String? categoryId,
  }) async {
    try {
      final queryParams = {
        'username': username,
        'password': password,
        'action': 'get_series',
      };
      if (categoryId != null) {
        queryParams['category_id'] = categoryId;
      }

      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: queryParams,
        options: Options(
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Obtém informações de uma série específica
  Future<Map<String, dynamic>?> getSeriesInfo(
    String baseUrl,
    String username,
    String password,
    String seriesId,
  ) async {
    try {
      final response = await _dio.get(
        '$baseUrl/player_api.php',
        queryParameters: {
          'username': username,
          'password': password,
          'action': 'get_series_info',
          'series_id': seriesId,
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode == 200 && response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        // Normalizar a estrutura de episódios se necessário
        if (data.containsKey('episodes')) {
          final episodes = data['episodes'];
          if (episodes is List) {
            // Se episodes é uma lista, converter para um mapa organizado por temporada
            final episodesMap = <String, Map<String, dynamic>>{};
            final episodesList = List<dynamic>.from(episodes);
            for (int i = 0; i < episodesList.length; i++) {
              final episode = episodesList[i];
              if (episode is Map) {
                final episodeMap = Map<String, dynamic>.from(episode);
                final seasonNum = episodeMap['season']?.toString() ?? 
                                 episodeMap['season_number']?.toString() ?? 
                                 '1';
                final episodeNum = episodeMap['episode_num']?.toString() ?? 
                                  episodeMap['episode']?.toString() ?? 
                                  episodeMap['episode_number']?.toString() ??
                                  i.toString();
                
                if (!episodesMap.containsKey(seasonNum)) {
                  episodesMap[seasonNum] = <String, dynamic>{};
                }
                episodesMap[seasonNum]![episodeNum] = episodeMap;
              }
            }
            data['episodes'] = episodesMap;
          } else if (episodes is Map) {
            // Já está no formato correto
            data['episodes'] = Map<String, dynamic>.from(episodes);
          }
        }
        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

