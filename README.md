# 🎬 ActorAssist

**Un asistente inteligente para actores** que utiliza IA para analizar guiones, ensayar diálogos y gestionar personajes.

## 📱 Descripción del Proyecto

ActorAssist es una aplicación móvil desarrollada en Flutter que ayuda a los actores a:
- 📜 Analizar guiones con Inteligencia Artificial (Gemini)
- 🎤 Practicar y grabar diálogos con feedback de IA
- 🎭 Gestionar biblioteca de personajes
- 📅 Organizar audiciones y ensayos

### Proyecto Final - Programación Mobile con Flutter
**Fecha de entrega:** 10 de noviembre 2025

## 🏗️ Arquitectura

Este proyecto implementa **Clean Architecture** con 3 capas:

```
lib/
├── core/               # Constantes, errores, utilidades
│   ├── constants/
│   ├── errors/
│   ├── usecases/
│   └── utils/
├── data/               # Datos (Models, DataSources, Repositories)
│   ├── datasources/
│   │   ├── local/     # Hive (BD local)
│   │   └── remote/    # Gemini AI, Supabase
│   ├── models/
│   └── repositories/
├── domain/             # Lógica de negocio (Entities, UseCases)
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/       # UI (Screens, Widgets, Providers)
    ├── providers/     # Riverpod
    ├── screens/
    └── widgets/
```

## ✨ Funcionalidades Principales

### 1. 📜 Análisis de Guiones con IA
- Subir guiones en formato PDF o TXT
- Análisis automático con Gemini AI que extrae:
  - Personajes y sus características
  - Arcos dramáticos
  - Tono y género
  - Diálogos clave
  - Insights sobre estructura narrativa

### 2. 🎤 Ensayo de Diálogos con Grabación
- Grabar lectura de diálogos
- Feedback automático de IA sobre interpretación
- Historial de grabaciones
- Comparación con análisis del guión

### 3. 🎭 Biblioteca de Personajes
- Guardar análisis de personajes
- Notas personales sobre cada rol
- Galería de imágenes de referencia
- Sincronización con Supabase
- Cache local con Hive

### 4. 📅 Calendario de Ensayos y Audiciones
- Gestión de audiciones y ensayos
- Recordatorios con notificaciones
- Preparación de escenas específicas
- Integración con guiones analizados

## 🛠️ Tecnologías Utilizadas

### Framework y Lenguaje
- **Flutter** 3.35.4
- **Dart** 3.9.2

### Gestión de Estado
- **Riverpod** 2.5.1 - Estado global reactivo

### Base de Datos
- **Hive** 2.2.3 - BD local NoSQL
- **Supabase** 2.5.6 - Backend en la nube

### Inteligencia Artificial
- **Google Gemini AI** (gemini-1.5-flash) - Análisis de guiones y feedback

### Paquetes Principales
```yaml
# UI y Widgets
- table_calendar: ^3.1.2          # Calendario
- cached_network_image: ^3.3.1    # Imágenes

# Archivos
- file_picker: ^8.0.0+1           # Selección de archivos
- syncfusion_flutter_pdfviewer    # Visualización de PDFs

# Audio
- record: ^5.1.0                  # Grabación de audio
- audioplayers: ^6.0.0            # Reproducción

# Permisos y Utilidades
- permission_handler: ^11.3.1     # Permisos del sistema
- uuid: ^4.4.0                    # Generación de IDs
- intl: ^0.19.0                   # Internacionalización
- equatable: ^2.0.5               # Comparación de objetos
- dartz: ^0.10.1                  # Programación funcional
```

## 🚀 Instalación y Configuración

### Requisitos Previos
- Flutter SDK 3.35.4 o superior
- Dart 3.9.2 o superior
- Android Studio / VS Code
- Cuenta de Supabase (gratis)
- API Key de Google Gemini (gratis)

### Pasos de Instalación

1. **Clonar el repositorio**
```bash
git clone https://github.com/TU_USUARIO/actor_assist.git
cd actor_assist
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Generar archivos de código**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Configurar API Keys**

Edita el archivo `lib/core/constants/app_constants.dart`:

```dart
// Supabase - Obtén en https://supabase.com
static const String supabaseUrl = 'TU_SUPABASE_URL';
static const String supabaseAnonKey = 'TU_SUPABASE_ANON_KEY';

// Gemini AI - Obtén en https://makersuite.google.com/app/apikey
static const String geminiApiKey = 'TU_GEMINI_API_KEY';
```

5. **Ejecutar la aplicación**
```bash
flutter run
```

## 📋 Configuración de Supabase

1. Crea una cuenta en [https://supabase.com](https://supabase.com)
2. Crea un nuevo proyecto
3. Copia la URL y la Anon Key desde Settings > API
4. (Opcional) Crea tablas para sincronización en la nube

## 🔑 Obtener API Key de Gemini

1. Ve a [https://makersuite.google.com/app/apikey](https://makersuite.google.com/app/apikey)
2. Inicia sesión con tu cuenta de Google
3. Crea una nueva API Key
4. Cópiala en `app_constants.dart`

## 🗺️ Roadmap

- [x] Configuración inicial del proyecto
- [x] Implementación de Clean Architecture
- [x] Integración con Hive (BD local)
- [x] Integración con Gemini AI
- [x] Configuración de Supabase
- [x] Pantallas básicas de navegación
- [ ] Implementación completa de análisis de guiones
- [ ] Funcionalidad de grabación de audio
- [ ] Gestión de personajes con galería
- [ ] Sistema de notificaciones
- [ ] Tests unitarios y de integración

## 📄 Licencia

Este proyecto es un trabajo académico para el curso de Programación Mobile con Flutter.

---

**Desarrollado con ❤️ y Flutter**
