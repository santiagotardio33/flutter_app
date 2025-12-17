import 'package:flutter/foundation.dart';
import '../models/session_model.dart';
import '../services/api_service.dart';

class SessionProvider with ChangeNotifier {
  final ApiService apiService;

  List<SessionModel> _sessions = [];
  bool _isLoading = false;
  String? _error;

  SessionProvider({required this.apiService});

  List<SessionModel> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSessions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getSessions();
      if (response.statusCode == 200) {
        _sessions = (response.data as List)
            .map((json) => SessionModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar sesiones: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSessionsByEvent(int eventId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getSessionsByEvent(eventId);
      if (response.statusCode == 200) {
        _sessions = (response.data as List)
            .map((json) => SessionModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar sesiones: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSessionsBySpeaker(int speakerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getSessionsBySpeaker(speakerId);
      if (response.statusCode == 200) {
        _sessions = (response.data as List)
            .map((json) => SessionModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar sesiones: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSession(SessionModel session) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.createSession(session.toJson());
      if (response.statusCode == 201) {
        await loadSessions();
        return true;
      }
    } catch (e) {
      _error = 'Error al crear sesión: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateSession(int id, SessionModel session) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.updateSession(id, session.toJson());
      if (response.statusCode == 200) {
        await loadSessions();
        return true;
      }
    } catch (e) {
      _error = 'Error al actualizar sesión: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteSession(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteSession(id);
      if (response.statusCode == 204) {
        await loadSessions();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar sesión: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

