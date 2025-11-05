import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Servicio para manejar notificaciones locales de recordatorios de eventos
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  /// Inicializar el servicio de notificaciones
  Future<void> initialize() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    // Configuración para Android
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuración para iOS
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Inicializar timezone
    tz.initializeTimeZones();
  }

  /// Callback cuando se toca una notificación
  void _onNotificationTapped(NotificationResponse response) {
    // Aquí puedes manejar la acción cuando el usuario toca la notificación
    // Por ejemplo, navegar a la pantalla del evento
  }

  /// Programar un recordatorio para un evento
  Future<void> scheduleEventReminder({
    required String eventId,
    required String eventTitle,
    required DateTime eventDateTime,
    required String eventType,
  }) async {
    try {
      // Crear notificación 1 hora antes del evento
      final reminderTime = eventDateTime.subtract(const Duration(hours: 1));
      final now = DateTime.now();

      // Si el tiempo de recordatorio es en el futuro, programar la notificación
      if (reminderTime.isAfter(now)) {
        _scheduleNotificationAsync(
          eventId.hashCode,
          '📅 Recordatorio: $eventTitle',
          'Tu evento de $eventType es en 1 hora',
          reminderTime,
        );
      }

      // También crear notificación el mismo día a las 8:00 AM si el evento es hoy o después
      if (eventDateTime.isAfter(now)) {
        final morningReminderTime = DateTime(
          eventDateTime.year,
          eventDateTime.month,
          eventDateTime.day,
          8,
          0,
        );

        if (morningReminderTime.isAfter(now) &&
            morningReminderTime.isBefore(eventDateTime)) {
          _scheduleNotificationAsync(
            eventId.hashCode + 1,
            '🎬 ¡Hoy es el día!',
            '$eventTitle - $eventType a las ${eventDateTime.hour}:${eventDateTime.minute.toString().padLeft(2, '0')}',
            morningReminderTime,
          );
        }
      }
    } catch (e) {
      debugPrint('Error al programar recordatorio: $e');
    }
  }

  /// Programar notificación de forma asincrónica sin bloquear
  void _scheduleNotificationAsync(
    int id,
    String title,
    String body,
    DateTime scheduledTime,
  ) {
    _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'event_reminders',
          'Recordatorios de Eventos',
          channelDescription: 'Notificaciones de recordatorios para eventos del calendario',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    ).catchError((e) {
      debugPrint('Error al agendar notificación: $e');
    });
  }

  /// Cancelar recordatorio de un evento
  Future<void> cancelEventReminder(String eventId) async {
    try {
      await _flutterLocalNotificationsPlugin.cancel(eventId.hashCode);
      await _flutterLocalNotificationsPlugin.cancel(eventId.hashCode + 1);
    } catch (e) {
      debugPrint('Error al cancelar recordatorio: $e');
    }
  }

  /// Cancelar todas las notificaciones
  Future<void> cancelAllNotifications() async {
    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error al cancelar todas las notificaciones: $e');
    }
  }

  /// Obtener todas las notificaciones pendientes
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    } catch (e) {
      debugPrint('Error al obtener notificaciones pendientes: $e');
      return [];
    }
  }
}
