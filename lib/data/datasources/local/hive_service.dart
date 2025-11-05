import 'package:hive_flutter/hive_flutter.dart';
import '../../models/script_model.dart';
import '../../models/character_model.dart';
import '../../models/recording_model.dart';
import '../../models/event_model.dart';
import '../../../core/constants/app_constants.dart';

/// Servicio para inicializar y gestionar Hive
class HiveService {
  static Future<void> init() async {
    // Inicializar Hive
    await Hive.initFlutter();

    // Registrar adapters
    Hive.registerAdapter(ScriptModelAdapter());
    Hive.registerAdapter(ScriptAnalysisModelAdapter());
    Hive.registerAdapter(CharacterInfoModelAdapter());
    Hive.registerAdapter(CharacterModelAdapter());
    Hive.registerAdapter(RecordingModelAdapter());
    Hive.registerAdapter(EventModelAdapter());

    // Abrir cajas
    await Hive.openBox<ScriptModel>(AppConstants.scriptsBoxName);
    await Hive.openBox<CharacterModel>(AppConstants.charactersBoxName);
    await Hive.openBox<RecordingModel>(AppConstants.recordingsBoxName);
    await Hive.openBox<EventModel>(AppConstants.eventsBoxName);
    await Hive.openBox(AppConstants.settingsBoxName);
  }

  static Box<ScriptModel> get scriptsBox =>
      Hive.box<ScriptModel>(AppConstants.scriptsBoxName);

  static Box<CharacterModel> get charactersBox =>
      Hive.box<CharacterModel>(AppConstants.charactersBoxName);

  static Box<RecordingModel> get recordingsBox =>
      Hive.box<RecordingModel>(AppConstants.recordingsBoxName);

  static Box<EventModel> get eventsBox =>
      Hive.box<EventModel>(AppConstants.eventsBoxName);

  static Box get settingsBox => Hive.box(AppConstants.settingsBoxName);
}
