class M3UParser {
  /// Extrai base_url, username e password de uma URL M3U
  /// Formato esperado: http://domain.com/get.php?username=USER&password=PASS&type=m3u_plus
  /// ou: http://domain.com/username/password/get.php?type=m3u_plus
  static M3UInfo? parseUrl(String m3uUrl) {
    try {
      final uri = Uri.parse(m3uUrl);
      
      // Tentar extrair de query parameters
      final username = uri.queryParameters['username'];
      final password = uri.queryParameters['password'];
      
      if (username != null && password != null) {
        // Construir base URL removendo o path e query parameters
        final baseUrl = '${uri.scheme}://${uri.host}${uri.port != 80 && uri.port != 443 ? ':${uri.port}' : ''}';
        return M3UInfo(
          baseUrl: baseUrl,
          username: username,
          password: password,
        );
      }
      
      // Tentar extrair do path: /username/password/get.php
      final pathSegments = uri.pathSegments;
      if (pathSegments.length >= 2) {
        final potentialUsername = pathSegments[pathSegments.length - 2];
        final potentialPassword = pathSegments[pathSegments.length - 1];
        
        // Verificar se não são apenas "get.php" ou similar
        if (potentialUsername != 'get.php' && 
            potentialPassword != 'get.php' &&
            !potentialUsername.contains('.') &&
            !potentialPassword.contains('.')) {
          final baseUrl = '${uri.scheme}://${uri.host}${uri.port != 80 && uri.port != 443 ? ':${uri.port}' : ''}';
          return M3UInfo(
            baseUrl: baseUrl,
            username: potentialUsername,
            password: potentialPassword,
          );
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// Valida se a URL M3U tem um formato válido
  static bool isValidM3UUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
}

class M3UInfo {
  final String baseUrl;
  final String username;
  final String password;

  M3UInfo({
    required this.baseUrl,
    required this.username,
    required this.password,
  });
  
  /// Constrói a URL da API player_api.php
  String get apiUrl => '$baseUrl/player_api.php';
  
  /// Constrói a URL de autenticação
  String get authUrl => '$apiUrl?username=$username&password=$password';
}

