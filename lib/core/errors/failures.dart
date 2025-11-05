import 'package:equatable/equatable.dart';

/// Clase base para todos los errores de la aplicación
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Errores del servidor
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error del servidor']);
}

/// Errores de caché/base de datos local
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Error de caché']);
}

/// Errores de validación
class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Error de validación']);
}

/// Errores de red
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Error de conexión']);
}

/// Errores de autenticación
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Error de autenticación']);
}

/// Errores de IA
class AIFailure extends Failure {
  const AIFailure([super.message = 'Error al procesar con IA']);
}

/// Errores de permisos
class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permiso denegado']);
}

/// Errores de archivos
class FileFailure extends Failure {
  const FileFailure([super.message = 'Error al procesar archivo']);
}
