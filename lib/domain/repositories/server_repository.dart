import '../entities/server_entity.dart';

abstract class ServerRepository {
  Future<List<ServerEntity>> getAllServers();
  Future<ServerEntity?> getServerById(int id);
  Future<int> insertServer(ServerEntity server);
  Future<bool> updateServer(ServerEntity server);
  Future<bool> deleteServer(int id);
  Future<bool> testServer(ServerEntity server);
}

