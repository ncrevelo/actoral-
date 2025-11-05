import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/notification_service.dart';

/// Provider para el servicio de notificaciones
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
