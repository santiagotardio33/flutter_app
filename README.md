# EMSX Flutter App

Aplicación Flutter profesional para la gestión de eventos del sistema EMSX (Event Management System).

## Características

- ✅ Autenticación completa (Login y Registro)
- ✅ Gestión de Eventos (CRUD completo)
- ✅ Gestión de Sesiones (CRUD completo)
- ✅ Gestión de Speakers (CRUD completo)
- ✅ Gestión de Participantes (CRUD completo)
- ✅ Gestión de Registros (CRUD completo)
- ✅ Gestión de Asistencias (CRUD completo)
- ✅ Dashboard con resumen de datos
- ✅ UI moderna y responsiva
- ✅ Manejo de estado con Provider
- ✅ Navegación intuitiva

## Requisitos

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Backend Spring Boot ejecutándose en `http://localhost:9090`

## Instalación

1. Asegúrate de tener Flutter instalado:
```bash
flutter --version
```

2. Instala las dependencias:
```bash
cd flutter_app
flutter pub get
```

3. Configura la URL del backend en `lib/services/api_service.dart` si es necesario:
```dart
static const String baseUrl = 'http://localhost:9090/api';
```

Para dispositivos Android, si usas un emulador, cambia `localhost` por `10.0.2.2`.

Para dispositivos iOS, usa `localhost` o la IP de tu máquina.

## Ejecución

```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── core/                     # Código base y reutilizable
│   ├── mvi/                  # Arquitectura MVI base
│   │   ├── base_state.dart
│   │   ├── base_intent.dart
│   │   ├── base_viewmodel.dart
│   │   └── README.md
│   ├── theme/                # Sistema de diseño
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── app_spacing.dart
│   │   └── app_theme.dart
│   └── widgets/              # Widgets reutilizables
│       ├── app_card.dart
│       ├── app_button.dart
│       ├── app_text_field.dart
│       ├── app_loading.dart
│       ├── app_error.dart
│       └── app_empty_state.dart
├── features/                 # Módulos por feature (MVI)
│   └── events/
│       ├── mvi/
│       │   ├── event_state.dart
│       │   ├── event_intent.dart
│       │   └── event_viewmodel.dart
│       └── ui/
│           ├── events_screen_mvi.dart
│           └── event_form_screen_mvi.dart
├── models/                   # Modelos de datos
│   ├── event_model.dart
│   ├── session_model.dart
│   ├── speaker_model.dart
│   ├── participant_model.dart
│   ├── registration_model.dart
│   ├── attendance_model.dart
│   └── auth_model.dart
├── providers/                # Providers legacy (en migración a MVI)
│   ├── auth_provider.dart
│   ├── event_provider.dart
│   └── ...
├── screens/                  # Pantallas legacy (en migración a MVI)
│   ├── auth/
│   ├── home/
│   └── ...
└── services/                 # Servicios API
    └── api_service.dart
```

## Arquitectura MVI

La aplicación utiliza el patrón **Model-View-Intent (MVI)** para una arquitectura limpia:

- **Model (Estado)**: Estado inmutable que representa los datos actuales
- **View (Vista)**: UI que muestra el estado y envía intents
- **Intent (Intención)**: Acciones del usuario que modifican el estado
- **ViewModel**: Procesa intents y actualiza el estado

Ver [core/mvi/README.md](lib/core/mvi/README.md) para más detalles.

## Endpoints Utilizados

### Autenticación
- `POST /api/auth/login` - Iniciar sesión
- `POST /api/auth/register` - Registrarse
- `GET /api/auth/me` - Obtener usuario actual

### Eventos
- `GET /api/events` - Listar eventos
- `GET /api/events/{id}` - Obtener evento
- `POST /api/events` - Crear evento
- `PUT /api/events/{id}` - Actualizar evento
- `DELETE /api/events/{id}` - Eliminar evento

### Sesiones
- `GET /api/sessions` - Listar sesiones
- `GET /api/sessions/{id}` - Obtener sesión
- `GET /api/sessions/by-event/{eventId}` - Sesiones por evento
- `GET /api/sessions/by-speaker/{speakerId}` - Sesiones por speaker
- `POST /api/sessions` - Crear sesión
- `PUT /api/sessions/{id}` - Actualizar sesión
- `DELETE /api/sessions/{id}` - Eliminar sesión

### Speakers
- `GET /api/speakers` - Listar speakers
- `GET /api/speakers/{id}` - Obtener speaker
- `POST /api/speakers` - Crear speaker
- `PUT /api/speakers/{id}` - Actualizar speaker
- `DELETE /api/speakers/{id}` - Eliminar speaker

### Participantes
- `GET /api/participants` - Listar participantes
- `GET /api/participants/{id}` - Obtener participante
- `POST /api/participants` - Crear participante
- `PUT /api/participants/{id}` - Actualizar participante
- `DELETE /api/participants/{id}` - Eliminar participante

### Registros
- `GET /api/registrations` - Listar registros
- `GET /api/registrations/{id}` - Obtener registro
- `POST /api/registrations` - Crear registro
- `PUT /api/registrations/{id}` - Actualizar registro
- `DELETE /api/registrations/{id}` - Eliminar registro

### Asistencias
- `GET /api/attendances` - Listar asistencias
- `GET /api/attendances/{id}` - Obtener asistencia
- `POST /api/attendances` - Crear asistencia
- `PUT /api/attendances/{id}` - Actualizar asistencia
- `DELETE /api/attendances/{id}` - Eliminar asistencia

## Características Técnicas

- **Arquitectura**: MVI (Model-View-Intent) con Provider Pattern
- **HTTP Client**: Dio para peticiones HTTP
- **Almacenamiento**: SharedPreferences para persistencia de tokens
- **UI**: Material Design 3 con temas claro/oscuro completamente definidos
- **Navegación**: NavigationBar con 7 secciones principales
- **Widgets Reutilizables**: Componentes consistentes siguiendo el patrón MVI
- **Tema Completo**: Colores, tipografía y espaciado estandarizados

## Notas

- La aplicación requiere que el backend Spring Boot esté ejecutándose
- El token JWT se almacena automáticamente después del login
- Todas las peticiones incluyen el token JWT en el header Authorization
- La aplicación soporta modo claro y oscuro automático según el sistema

## Desarrollo

Para contribuir o modificar la aplicación:

1. Asegúrate de seguir las convenciones de Flutter
2. Usa `flutter analyze` para verificar el código
3. Ejecuta `flutter format .` para formatear el código

## Licencia

Este proyecto es parte del sistema EMSX.

