import '../../../core/mvi/base_viewmodel.dart';
import '../../../core/mvi/base_intent.dart';
import '../../../services/api_service.dart';
import 'event_state.dart';
import 'event_intent.dart';
import '../../../models/event_model.dart';

class EventViewModel extends BaseViewModel {
  final ApiService apiService;
  
  EventState _state = const EventState();
  
  EventState get eventState => _state;
  
  EventViewModel({required this.apiService});

  @override
  Future<void> processIntent(BaseIntent intent) async {
    if (intent is LoadEventsIntent || intent is RefreshEventsIntent) {
      await _loadEvents();
    } else if (intent is CreateEventIntent) {
      await _createEvent(intent.event);
    } else if (intent is UpdateEventIntent) {
      await _updateEvent(intent.id, intent.event);
    } else if (intent is DeleteEventIntent) {
      await _deleteEvent(intent.id);
    }
  }

  // Métodos públicos que retornan el resultado
  Future<bool> createEvent(EventModel event) async {
    return await _createEvent(event);
  }

  Future<bool> updateEvent(int id, EventModel event) async {
    return await _updateEvent(id, event);
  }

  Future<bool> deleteEvent(int id) async {
    return await _deleteEvent(id);
  }

  Future<void> _loadEvents() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final response = await apiService.getEvents();
      if (response.statusCode == 200) {
        final events = (response.data as List)
            .map((json) => EventModel.fromJson(json))
            .toList();
        _state = _state.copyWith(
          events: events,
          isLoading: false,
          error: null,
        );
      } else {
        _state = _state.copyWith(
          isLoading: false,
          error: 'Error al cargar eventos',
        );
      }
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: 'Error al cargar eventos: ${e.toString()}',
      );
    }
    notifyListeners();
  }

  Future<bool> _createEvent(EventModel event) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final response = await apiService.createEvent(event.toJson());
      if (response.statusCode == 201) {
        await _loadEvents();
        return true;
      } else {
        _state = _state.copyWith(
          isLoading: false,
          error: 'Error al crear evento',
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: 'Error al crear evento: ${e.toString()}',
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> _updateEvent(int id, EventModel event) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final response = await apiService.updateEvent(id, event.toJson());
      if (response.statusCode == 200) {
        await _loadEvents();
        return true;
      } else {
        _state = _state.copyWith(
          isLoading: false,
          error: 'Error al actualizar evento',
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: 'Error al actualizar evento: ${e.toString()}',
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> _deleteEvent(int id) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final response = await apiService.deleteEvent(id);
      if (response.statusCode == 204) {
        await _loadEvents();
        return true;
      } else {
        _state = _state.copyWith(
          isLoading: false,
          error: 'Error al eliminar evento',
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        error: 'Error al eliminar evento: ${e.toString()}',
      );
      notifyListeners();
      return false;
    }
  }
}

