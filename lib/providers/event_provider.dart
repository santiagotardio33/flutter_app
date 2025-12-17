import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventProvider with ChangeNotifier {
  final ApiService apiService;

  List<EventModel> _events = [];
  bool _isLoading = false;
  String? _error;

  EventProvider({required this.apiService});

  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getEvents();
      if (response.statusCode == 200) {
        _events = (response.data as List)
            .map((json) => EventModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar eventos: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<EventModel?> getEventById(int id) async {
    try {
      final response = await apiService.getEventById(id);
      if (response.statusCode == 200) {
        return EventModel.fromJson(response.data);
      }
    } catch (e) {
      debugPrint('Error al obtener evento: $e');
    }
    return null;
  }

  Future<bool> createEvent(EventModel event) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.createEvent(event.toJson());
      if (response.statusCode == 201) {
        await loadEvents();
        return true;
      }
    } catch (e) {
      _error = 'Error al crear evento: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateEvent(int id, EventModel event) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.updateEvent(id, event.toJson());
      if (response.statusCode == 200) {
        await loadEvents();
        return true;
      }
    } catch (e) {
      _error = 'Error al actualizar evento: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteEvent(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteEvent(id);
      if (response.statusCode == 204) {
        await loadEvents();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar evento: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

