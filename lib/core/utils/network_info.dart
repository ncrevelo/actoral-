/// Utilidad para verificar conectividad
library;

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  @override
  Future<bool> get isConnected async {
    // TODO: Implementar verificación real de conexión
    // Puedes usar connectivity_plus package
    return true;
  }
}
