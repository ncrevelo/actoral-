import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import 'dart:convert';

/// Servicio para interactuar con Gemini AI
class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConstants.geminiApiKey,
    );
  }

  /// Analiza un guión y devuelve información estructurada
  Future<Map<String, dynamic>> analyzeScript(String scriptContent) async {
    try {
      final prompt = '''
Analiza el siguiente guión de teatro/cine y proporciona un análisis detallado en formato JSON.

GUIÓN:
$scriptContent

Por favor, analiza el guión y devuelve un JSON con la siguiente estructura:
{
  "summary": "Resumen general del guión",
  "genre": "Género (Drama, Comedia, etc.)",
  "tone": "Tono general (Oscuro, Ligero, etc.)",
  "themes": ["tema1", "tema2", "tema3"],
  "characters": [
    {
      "name": "Nombre del personaje",
      "description": "Descripción del personaje",
      "role": "Protagonista/Antagonista/Secundario",
      "traits": ["característica1", "característica2"],
      "arc": "Descripción del arco dramático del personaje",
      "keyDialogues": ["diálogo importante 1", "diálogo importante 2"]
    }
  ],
  "insights": {
    "estructura": "Análisis de la estructura narrativa",
    "conflicto": "Descripción del conflicto principal",
    "climax": "Descripción del clímax"
  }
}

IMPORTANTE: Responde ÚNICAMENTE con el JSON, sin texto adicional.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      // Limpiar la respuesta para obtener solo el JSON
      String jsonText = response.text!.trim();

      // Remover markdown code blocks si existen
      if (jsonText.startsWith('```json')) {
        jsonText = jsonText.substring(7);
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
      }

      if (jsonText.endsWith('```')) {
        jsonText = jsonText.substring(0, jsonText.length - 3);
      }

      jsonText = jsonText.trim();

      // Intentar parsear el JSON que devuelve Gemini
      try {
        final parsed = jsonDecode(jsonText) as Map<String, dynamic>;
        return parsed;
      } catch (_) {
        // Si no es JSON válido, devolver el texto crudo bajo la llave rawResponse
        return {'rawResponse': jsonText};
      }
    } catch (e) {
      throw AIException('Error al analizar el guión: ${e.toString()}');
    }
  }

  /// Proporciona feedback sobre una interpretación de diálogo
  Future<String> provideFeedback({
    required String dialogue,
    required String characterContext,
    String? additionalNotes,
  }) async {
    try {
      final prompt = '''
Eres un coach de actuación profesional. Proporciona feedback constructivo sobre la interpretación de un diálogo.

CONTEXTO DEL PERSONAJE:
$characterContext

DIÁLOGO A INTERPRETAR:
$dialogue

${additionalNotes != null ? 'NOTAS ADICIONALES:\n$additionalNotes' : ''}

Por favor, proporciona:
1. Análisis emocional del diálogo
2. Sugerencias de interpretación
3. Puntos clave a enfatizar
4. Posibles motivaciones del personaje
5. Una puntuación de confianza (0-100) para la interpretación sugerida

Formato de respuesta en JSON:
{
  "emotionalAnalysis": "Análisis emocional",
  "suggestions": ["sugerencia1", "sugerencia2"],
  "keyPoints": ["punto1", "punto2"],
  "motivations": "Motivaciones del personaje",
  "confidenceScore": 85
}
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      return response.text!;
    } catch (e) {
      throw AIException('Error al generar feedback: ${e.toString()}');
    }
  }

  /// Genera sugerencias para preparación de audición
  Future<String> generateAuditionPrep({
    required String characterName,
    required String scriptSummary,
    required String sceneContext,
  }) async {
    try {
      final prompt = '''
Eres un coach de audiciones profesional. Ayuda al actor a prepararse para una audición.

PERSONAJE: $characterName
RESUMEN DEL GUIÓN: $scriptSummary
CONTEXTO DE LA ESCENA: $sceneContext

Proporciona:
1. Ejercicios de preparación específicos
2. Aspectos emocionales a explorar
3. Consejos para la audición
4. Posibles preguntas del director y cómo responderlas

Responde de manera clara y estructurada.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      return response.text!;
    } catch (e) {
      throw AIException(
          'Error al generar preparación de audición: ${e.toString()}');
    }
  }

  /// Chat conversacional sobre un guión
  Future<String> chatAboutScript({
    required String scriptContent,
    required String userMessage,
  }) async {
    try {
      final prompt = '''
Eres un asistente de análisis de guiones para actores. El usuario te está pidiendo que analices y respondas preguntas sobre el siguiente guión:

GUIÓN:
$scriptContent

PREGUNTA DEL USUARIO:
$userMessage

Responde de manera concisa, informativa y útil para un actor que necesita entender mejor el guión. Si la pregunta no está relacionada con el guión, educadamente redirige la conversación.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      return response.text!;
    } catch (e) {
      throw AIException('Error al procesar tu pregunta: ${e.toString()}');
    }
  }

  /// Chat conversacional sobre un personaje
  Future<String> chatAboutCharacter({
    required String characterName,
    required String characterDescription,
    required String characterRole,
    required List<String> characterTraits,
    required String emotionalRange,
    required String userMessage,
  }) async {
    try {
      final traitsText = characterTraits.join(', ');

      final prompt = '''
Eres un coach de actuación experto. El usuario está trabajando con el siguiente personaje y tiene preguntas sobre cómo interpretarlo:

PERSONAJE:
- Nombre: $characterName
- Rol: $characterRole
- Descripción: $characterDescription
- Características: $traitsText
- Rango Emocional: $emotionalRange

PREGUNTA DEL USUARIO:
$userMessage

Responde de manera profesional y constructiva, ofreciendo consejos útiles para que el actor pueda dar vida a este personaje de forma más efectiva. Considera la psicología del personaje, su motivación y sus objetivos en tus respuestas.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      return response.text!;
    } catch (e) {
      throw AIException('Error al procesar tu pregunta: ${e.toString()}');
    }
  }

  /// Proporciona feedback sobre una grabación de ensayo
  Future<Map<String, dynamic>> analyzeRecording({
    required String recordingTitle,
    required String characterName,
    required String scriptContext,
  }) async {
    try {
      final prompt = '''
Eres un director de cine y coach de actuación experto. El actor ha grabado un ensayo y quiere recibir feedback profesional.

GRABACIÓN: $recordingTitle
PERSONAJE: $characterName
CONTEXTO DEL GUIÓN: $scriptContext

Analiza la grabación de ensayo y proporciona feedback detallado en formato JSON con la siguiente estructura:
{
  "overallImpression": "Tu impresión general sobre la actuación (1-2 párrafos)",
  "emotionalConnection": "Análisis sobre la conexión emocional del actor con el personaje",
  "diction": "Evaluación de la dicción, entonación y claridad del diálogo",
  "strengths": ["fortaleza1", "fortaleza2", "fortaleza3"],
  "areasForImprovement": ["área1", "área2", "área3"],
  "specificAdvice": "Consejos específicos y accionables para mejorar",
  "confidenceScore": 75
}

IMPORTANTE: Responde ÚNICAMENTE con el JSON, sin texto adicional.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      String jsonText = response.text!.trim();

      if (jsonText.startsWith('```json')) {
        jsonText = jsonText.substring(7);
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
      }

      if (jsonText.endsWith('```')) {
        jsonText = jsonText.substring(0, jsonText.length - 3);
      }

      jsonText = jsonText.trim();

      try {
        final parsed = jsonDecode(jsonText) as Map<String, dynamic>;
        return parsed;
      } catch (_) {
        return {'overallImpression': jsonText, 'confidenceScore': 0.0};
      }
    } catch (e) {
      throw AIException('Error al analizar la grabación: ${e.toString()}');
    }
  }

  /// Analiza un evento del calendario y proporciona preparación y consejos
  Future<Map<String, dynamic>> analyzeEvent({
    required String eventTitle,
    required String eventType,
    required String eventDescription,
    required DateTime eventDateTime,
  }) async {
    try {
      final eventTypeLabel = _getEventTypeLabel(eventType);
      final formattedDate = '${eventDateTime.day}/${eventDateTime.month}/${eventDateTime.year} a las ${eventDateTime.hour}:${eventDateTime.minute.toString().padLeft(2, '0')}';

      final prompt = '''
Eres un coach de actuación profesional y experto en preparación para eventos del mundo del teatro y cine. El actor tiene un próximo evento y necesita consejos de preparación.

EVENTO: $eventTitle
TIPO: $eventTypeLabel
FECHA Y HORA: $formattedDate
DESCRIPCIÓN: $eventDescription

Analiza este evento y proporciona análisis detallado en formato JSON con la siguiente estructura:
{
  "eventAnalysis": "Análisis detallado del tipo de evento y qué esperar (2-3 párrafos)",
  "preparationSteps": ["paso1", "paso2", "paso3", "paso4", "paso5"],
  "mentalPreparation": "Consejos para la preparación mental y emocional",
  "clothingAndPresentation": "Recomendaciones sobre vestuario, apariencia y presentación",
  "possibleQuestions": ["pregunta1", "pregunta2", "pregunta3"],
  "suggestedResponses": {
    "pregunta1": "Respuesta sugerida",
    "pregunta2": "Respuesta sugerida",
    "pregunta3": "Respuesta sugerida"
  },
  "confidenceBooster": "Motivación y consejos para aumentar la confianza",
  "importanceRating": 9
}

IMPORTANTE: Responde ÚNICAMENTE con el JSON, sin texto adicional.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      String jsonText = response.text!.trim();

      if (jsonText.startsWith('```json')) {
        jsonText = jsonText.substring(7);
      } else if (jsonText.startsWith('```')) {
        jsonText = jsonText.substring(3);
      }

      if (jsonText.endsWith('```')) {
        jsonText = jsonText.substring(0, jsonText.length - 3);
      }

      jsonText = jsonText.trim();

      try {
        final parsed = jsonDecode(jsonText) as Map<String, dynamic>;
        return parsed;
      } catch (_) {
        return {'eventAnalysis': jsonText, 'importanceRating': 0};
      }
    } catch (e) {
      throw AIException('Error al analizar el evento: ${e.toString()}');
    }
  }

  /// Proporciona respuesta conversacional sobre un evento
  Future<String> chatAboutEvent({
    required String eventTitle,
    required String eventType,
    required String eventDescription,
    required String userMessage,
  }) async {
    try {
      final eventTypeLabel = _getEventTypeLabel(eventType);

      final prompt = '''
Eres un coach de actuación experto. El actor está preparándose para el siguiente evento y tiene una pregunta específica:

EVENTO: $eventTitle
TIPO: $eventTypeLabel
DESCRIPCIÓN: $eventDescription

PREGUNTA DEL USUARIO:
$userMessage

Responde de manera profesional, empática y constructiva. Proporciona consejos específicos y útiles basados en el tipo de evento y la pregunta del usuario.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw AIException('No se recibió respuesta de Gemini');
      }

      return response.text!;
    } catch (e) {
      throw AIException('Error al procesar tu pregunta: ${e.toString()}');
    }
  }

  String _getEventTypeLabel(String type) {
    switch (type) {
      case 'audition':
        return 'Audición';
      case 'rehearsal':
        return 'Ensayo';
      case 'performance':
        return 'Presentación/Función';
      case 'callback':
        return 'Llamada de retorno (Callback)';
      default:
        return 'Evento';
    }
  }
}
