/// Constantes de la aplicación
library;

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'ActorAssist';
  static const String appVersion = '1.0.0';

  // Supabase (Configura estos valores después)
  static const String supabaseUrl = 'https://jswafahoxggebseilxzs.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Impzd2FmYWhveGdnZWJzZWlseHpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE5NDA5MjcsImV4cCI6MjA3NzUxNjkyN30.h2F8p2o0WIXdEQxGKqJ1fy4RowV2ITeZpg1HTV7haVU';
  // Supabase Storage bucket name
  static const String supabaseStorageBucket = 'scripts';

  // Gemini AI (Configura este valor después)
  static const String geminiApiKey = 'AIzaSyC2RjHSQkB1n9_wnTINZKm_s4FRjoXj9RY';

  // Hive Box Names
  static const String scriptsBoxName = 'scripts';
  static const String charactersBoxName = 'characters';
  static const String recordingsBoxName = 'recordings';
  static const String eventsBoxName = 'events';
  static const String settingsBoxName = 'settings';

  // File Extensions
  static const List<String> allowedScriptExtensions = ['pdf', 'txt', 'md'];

  // PDF extraction is now handled locally using syncfusion_flutter_pdf
  // No endpoint needed anymore

  // Audio
  static const int maxRecordingDurationMinutes = 30;
  static const String audioFileExtension = 'm4a';

  // Limits
  static const int maxScriptSizeBytes = 10 * 1024 * 1024; // 10MB
  static const int maxCharactersPerScript = 50;
  static const int maxImagesPerCharacter = 10;
}

class AppStrings {
  AppStrings._();

  // General
  static const String loading = 'Cargando...';
  static const String error = 'Error';
  static const String success = 'Éxito';
  static const String cancel = 'Cancelar';
  static const String save = 'Guardar';
  static const String delete = 'Eliminar';
  static const String edit = 'Editar';
  static const String retry = 'Reintentar';

  // Home
  static const String homeTitle = 'ActorAssist';
  static const String scriptsTab = 'Guiones';
  static const String charactersTab = 'Personajes';
  static const String rehearsalsTab = 'Ensayos';
  static const String calendarTab = 'Calendario';

  // Scripts
  static const String analyzeScript = 'Analizar Guión';
  static const String uploadScript = 'Subir Guión';
  static const String scriptAnalysis = 'Análisis del Guión';
  static const String noScripts = 'No hay guiones aún';

  // Characters
  static const String characterLibrary = 'Biblioteca de Personajes';
  static const String addCharacter = 'Agregar Personaje';
  static const String noCharacters = 'No hay personajes guardados';

  // Rehearsals
  static const String startRecording = 'Comenzar Grabación';
  static const String stopRecording = 'Detener Grabación';
  static const String playRecording = 'Reproducir';
  static const String noRecordings = 'No hay grabaciones';

  // Calendar
  static const String addEvent = 'Agregar Evento';
  static const String audition = 'Audición';
  static const String rehearsal = 'Ensayo';
  static const String noEvents = 'No hay eventos programados';

  // Errors
  static const String errorLoadingData = 'Error al cargar datos';
  static const String errorSavingData = 'Error al guardar datos';
  static const String errorAnalyzingScript = 'Error al analizar el guión';
  static const String errorRecording = 'Error al grabar';
  static const String permissionDenied = 'Permiso denegado';
  static const String noInternetConnection = 'Sin conexión a Internet';
}
