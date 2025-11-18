import 'package:drift/drift.dart';
import '../../domain/entities/server_entity.dart';
import '../../domain/repositories/server_repository.dart';
import '../datasources/local/app_database.dart';
import '../datasources/remote/xtream_api_service.dart';

class ServerRepositoryImpl implements ServerRepository {
  final AppDatabase _database;
  final XtreamApiService _apiService;

  ServerRepositoryImpl(this._database, this._apiService);

  @override
  Future<List<ServerEntity>> getAllServers() async {
    try {
      final servers = await _database.select(_database.servers).get();
      return servers.map((server) => ServerEntity(
        id: server.id,
        name: server.name,
        m3uUrl: server.m3uUrl,
        baseUrl: server.baseUrl,
        username: server.username,
        password: server.password,
        observations: server.observations,
        status: server.status,
        lastSync: server.lastSync,
        lastCheck: server.lastCheck,
        createdAt: server.createdAt,
      )).toList();
    } catch (e) {
      // Se houver erro no banco, retorna lista vazia
      return [];
    }
  }

  @override
  Future<ServerEntity?> getServerById(int id) async {
    final server = await (_database.select(_database.servers)
          ..where((s) => s.id.equals(id)))
        .getSingleOrNull();
    
    if (server == null) return null;
    
    return ServerEntity(
      id: server.id,
      name: server.name,
      m3uUrl: server.m3uUrl,
      baseUrl: server.baseUrl,
      username: server.username,
      password: server.password,
      observations: server.observations,
      status: server.status,
      lastSync: server.lastSync,
      lastCheck: server.lastCheck,
      createdAt: server.createdAt,
    );
  }

  @override
  Future<int> insertServer(ServerEntity server) async {
    try {
      return await _database.into(_database.servers).insert(
        ServersCompanion.insert(
          name: server.name,
          m3uUrl: server.m3uUrl,
          baseUrl: server.baseUrl,
          username: server.username,
          password: server.password,
          observations: Value(server.observations),
          status: Value(server.status),
          lastSync: Value(server.lastSync),
          lastCheck: Value(server.lastCheck),
        ),
      );
    } catch (e) {
      throw Exception('Erro ao inserir servidor: $e');
    }
  }

  @override
  Future<bool> updateServer(ServerEntity server) async {
    if (server.id == null) return false;
    
    final result = await (_database.update(_database.servers)
          ..where((s) => s.id.equals(server.id!)))
        .write(
      ServersCompanion(
        name: Value(server.name),
        m3uUrl: Value(server.m3uUrl),
        baseUrl: Value(server.baseUrl),
        username: Value(server.username),
        password: Value(server.password),
        observations: Value(server.observations),
        status: Value(server.status),
        lastSync: Value(server.lastSync),
        lastCheck: Value(server.lastCheck),
      ),
    );
    
    return result > 0;
  }

  @override
  Future<bool> deleteServer(int id) async {
    // Deletar dados relacionados primeiro
    await (_database.delete(_database.categories)
          ..where((c) => c.serverId.equals(id)))
        .go();
    await (_database.delete(_database.liveStreams)
          ..where((s) => s.serverId.equals(id)))
        .go();
    await (_database.delete(_database.vodStreams)
          ..where((s) => s.serverId.equals(id)))
        .go();
    await (_database.delete(_database.series)
          ..where((s) => s.serverId.equals(id)))
        .go();
    
    // Deletar servidor
    final result = await (_database.delete(_database.servers)
          ..where((s) => s.id.equals(id)))
        .go();
    
    return result > 0;
  }

  @override
  Future<bool> testServer(ServerEntity server) async {
    final isOnline = await _apiService.testServer(
      server.baseUrl,
      server.username,
      server.password,
    );
    
    // Atualizar status e última verificação no banco
    if (server.id != null) {
      await (_database.update(_database.servers)
            ..where((s) => s.id.equals(server.id!)))
          .write(ServersCompanion(
            status: Value(isOnline ? 'online' : 'offline'),
            lastCheck: Value(DateTime.now()),
          ));
    }
    
    return isOnline;
  }
}

