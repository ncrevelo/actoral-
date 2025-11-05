/// Excepciones personalizadas para manejo interno
library;

class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Error del servidor']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Error de caché']);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'Error de conexión']);
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Error de autenticación']);
}

class AIException implements Exception {
  final String message;
  AIException([this.message = 'Error al procesar con IA']);
}

class PermissionException implements Exception {
  final String message;
  PermissionException([this.message = 'Permiso denegado']);
}

class FileException implements Exception {
  final String message;
  FileException([this.message = 'Error al procesar archivo']);
}
