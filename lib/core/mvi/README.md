# Arquitectura MVI (Model-View-Intent)

Esta aplicación utiliza el patrón **Model-View-Intent (MVI)** para una arquitectura limpia y mantenible.

## Conceptos

### Model (Estado)
El **Model** representa el estado inmutable de la aplicación. Cada feature tiene su propio estado que contiene:
- Los datos actuales
- Estado de carga
- Errores (si los hay)

Ejemplo: `EventState` contiene la lista de eventos, si está cargando, y errores.

### View (Vista)
La **View** es la interfaz de usuario que:
- Muestra el estado actual
- Envía intents (acciones) al ViewModel
- Reacciona a cambios de estado

### Intent (Intención)
Los **Intents** representan las acciones del usuario:
- `LoadEventsIntent` - Cargar eventos
- `CreateEventIntent` - Crear un evento
- `UpdateEventIntent` - Actualizar un evento
- `DeleteEventIntent` - Eliminar un evento

### ViewModel
El **ViewModel** procesa los intents y actualiza el estado:
- Recibe intents del usuario
- Ejecuta operaciones (API calls)
- Actualiza el estado
- Notifica a la vista

## Flujo de Datos

```
Usuario → View → Intent → ViewModel → API → Estado → View
```

1. El usuario interactúa con la View
2. La View envía un Intent al ViewModel
3. El ViewModel procesa el Intent (llamadas API, lógica de negocio)
4. El ViewModel actualiza el Estado
5. La View reacciona al cambio de Estado y se actualiza

## Estructura de Archivos

```
features/
  events/
    mvi/
      event_state.dart      # Estado del módulo
      event_intent.dart     # Intents del módulo
      event_viewmodel.dart  # ViewModel del módulo
    ui/
      events_screen_mvi.dart      # Vista principal
      event_form_screen_mvi.dart  # Vista de formulario
```

## Ejemplo de Uso

### 1. Definir el Estado

```dart
class EventState extends BaseState {
  final List<EventModel> events;
  final bool isLoading;
  final String? error;
  
  const EventState({
    this.events = const [],
    this.isLoading = false,
    this.error,
  });
}
```

### 2. Definir los Intents

```dart
class LoadEventsIntent extends EventIntent {
  const LoadEventsIntent();
}

class CreateEventIntent extends EventIntent {
  final EventModel event;
  const CreateEventIntent(this.event);
}
```

### 3. Implementar el ViewModel

```dart
class EventViewModel extends BaseViewModel {
  EventState _state = const EventState();
  
  @override
  Future<void> processIntent(BaseIntent intent) async {
    if (intent is LoadEventsIntent) {
      await _loadEvents();
    } else if (intent is CreateEventIntent) {
      await _createEvent(intent.event);
    }
  }
}
```

### 4. Usar en la Vista

```dart
Consumer<EventViewModel>(
  builder: (context, viewModel, _) {
    final state = viewModel.eventState;
    
    if (state.isLoading) {
      return AppLoading();
    }
    
    if (state.hasError) {
      return AppError(message: state.error!);
    }
    
    return ListView.builder(
      itemCount: state.events.length,
      itemBuilder: (context, index) {
        return EventCard(event: state.events[index]);
      },
    );
  },
)
```

## Ventajas del Patrón MVI

1. **Separación de responsabilidades**: Cada componente tiene una responsabilidad clara
2. **Estado inmutable**: El estado no se modifica directamente, se crea uno nuevo
3. **Testeable**: Fácil de testear cada componente por separado
4. **Predecible**: El flujo de datos es unidireccional
5. **Mantenible**: Código más organizado y fácil de mantener

## Widgets Reutilizables

La aplicación incluye widgets reutilizables que siguen el patrón MVI:

- `AppCard` - Tarjetas consistentes
- `AppButton` - Botones con estilos predefinidos
- `AppTextField` - Campos de texto con validación
- `AppLoading` - Indicador de carga
- `AppError` - Manejo de errores
- `AppEmptyState` - Estado vacío

Todos estos widgets usan el tema definido en `core/theme/` para mantener consistencia visual.

