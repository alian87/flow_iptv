class ServerEntity {
  final int? id;
  final String name;
  final String m3uUrl;
  final String baseUrl;
  final String username;
  final String password;
  final String? observations;
  final String status;
  final DateTime? lastSync;
  final DateTime? lastCheck;
  final DateTime createdAt;

  ServerEntity({
    this.id,
    required this.name,
    required this.m3uUrl,
    required this.baseUrl,
    required this.username,
    required this.password,
    this.observations,
    this.status = 'offline',
    this.lastSync,
    this.lastCheck,
    required this.createdAt,
  });

  ServerEntity copyWith({
    int? id,
    String? name,
    String? m3uUrl,
    String? baseUrl,
    String? username,
    String? password,
    String? observations,
    String? status,
    DateTime? lastSync,
    DateTime? lastCheck,
    DateTime? createdAt,
  }) {
    return ServerEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      m3uUrl: m3uUrl ?? this.m3uUrl,
      baseUrl: baseUrl ?? this.baseUrl,
      username: username ?? this.username,
      password: password ?? this.password,
      observations: observations ?? this.observations,
      status: status ?? this.status,
      lastSync: lastSync ?? this.lastSync,
      lastCheck: lastCheck ?? this.lastCheck,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

