import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/event.dart';
import '../../providers/event_provider.dart';
import '../../providers/notification_provider.dart';
import 'event_detail_screen.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  void _showAddEventDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedType = 'audition';
    DateTime selectedDateTime = _selectedDay ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Evento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Título del Evento',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (Opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Evento',
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'audition',
                    child: const Text('Audición'),
                  ),
                  DropdownMenuItem(
                    value: 'rehearsal',
                    child: const Text('Ensayo'),
                  ),
                  DropdownMenuItem(
                    value: 'performance',
                    child: const Text('Presentación'),
                  ),
                  DropdownMenuItem(
                    value: 'callback',
                    child: const Text('Callback'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    selectedType = value;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Por favor ingresa un título'),
                  ),
                );
                return;
              }

              final eventType = _stringToEventType(selectedType);
              final event = Event(
                id: const Uuid().v4(),
                title: titleController.text.trim(),
                description: descriptionController.text.trim().isEmpty
                    ? null
                    : descriptionController.text.trim(),
                type: eventType,
                dateTime: selectedDateTime,
                createdAt: DateTime.now(),
              );

              final repository = ref.read(eventRepositoryProvider);
              final notificationService = ref.read(notificationServiceProvider);
              final result = await repository.createEvent(event);

              if (!context.mounted) return;
              Navigator.of(context).pop();

              result.fold(
                (failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${failure.toString()}')),
                  );
                },
                (_) {
                  // Programar recordatorios en background (no bloqueante)
                  notificationService.scheduleEventReminder(
                    eventId: event.id,
                    eventTitle: event.title,
                    eventDateTime: event.dateTime,
                    eventType: selectedType,
                  ).ignore();

                  ref.invalidate(eventsProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Evento agregado correctamente'),
                    ),
                  );
                },
              );
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  EventType _stringToEventType(String type) {
    switch (type) {
      case 'audition':
        return EventType.audition;
      case 'rehearsal':
        return EventType.rehearsal;
      case 'performance':
        return EventType.performance;
      case 'callback':
        return EventType.callback;
      default:
        return EventType.other;
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('📅 ${AppStrings.calendarTab}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Filtrar eventos
            },
          ),
        ],
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(eventsProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (events) {
          // Construir mapa de eventos por fecha
          final eventsByDate = _buildEventsByDate(events);

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) {
                    return isSameDay(_selectedDay, day);
                  },
                  eventLoader: (day) {
                    final date = DateTime(day.year, day.month, day.day);
                    return eventsByDate[date] ?? [];
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    cellMargin: const EdgeInsets.all(4),
                    defaultTextStyle: const TextStyle(fontSize: 13),
                    weekendTextStyle: const TextStyle(fontSize: 13),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(fontSize: 16),
                  ),
                  daysOfWeekHeight: 40,
                  rowHeight: 50,
                  sixWeekMonthsEnforced: false,
                ),
              ),
              Expanded(
                child: _selectedDay == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_note,
                              size: 80,
                              color: AppColors.calendarColor.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.noEvents,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Selecciona una fecha para ver eventos',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : _buildEventsList(_selectedDay!, eventsByDate),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_event_fab',
        onPressed: () => _showAddEventDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addEvent),
      ),
    );
  }

  Map<DateTime, List<dynamic>> _buildEventsByDate(List<Event> events) {
    final eventsByDate = <DateTime, List<dynamic>>{};
    for (final event in events) {
      final date = DateTime(event.dateTime.year, event.dateTime.month, event.dateTime.day);
      eventsByDate[date] = (eventsByDate[date] ?? [])..add(event);
    }
    return eventsByDate;
  }

  Widget _buildEventsList(DateTime selectedDay, Map<DateTime, List<dynamic>> eventsByDate) {
    final date = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
    final dayEvents = eventsByDate[date] ?? [];

    if (dayEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_available,
              size: 64,
              color: AppColors.calendarColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text('No hay eventos para esta fecha'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dayEvents.length,
      itemBuilder: (context, index) {
        final event = dayEvents[index] as Event;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(_getEventIcon(event.type)),
            title: Text(event.title),
            subtitle: event.description != null ? Text(event.description!) : null,
            trailing: Text(
              '${event.dateTime.hour}:${event.dateTime.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 12),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EventDetailScreen(event: event),
                ),
              );
            },
          ),
        );
      },
    );
  }

  IconData _getEventIcon(EventType type) {
    switch (type) {
      case EventType.audition:
        return Icons.mic;
      case EventType.rehearsal:
        return Icons.theater_comedy;
      case EventType.performance:
        return Icons.celebration;
      case EventType.callback:
        return Icons.phone_callback;
      case EventType.other:
        return Icons.event;
    }
  }
}
