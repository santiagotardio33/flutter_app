import 'package:flutter/foundation.dart';
import '../models/speaker_model.dart';
import '../services/api_service.dart';

class SpeakerProvider with ChangeNotifier {
  final ApiService apiService;

  List<SpeakerModel> _speakers = [];
  bool _isLoading = false;
  String? _error;

  SpeakerProvider({required this.apiService});

  List<SpeakerModel> get speakers => _speakers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSpeakers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Cargando speakers...');
      final response = await apiService.getSpeakers();
      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📦 Response data: ${response.data}');
      
      if (response.statusCode == 200) {
        _speakers = (response.data as List)
            .map((json) => SpeakerModel.fromJson(json))
            .toList();
        debugPrint('✅ Speakers cargados: ${_speakers.length}');
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar speakers: ${e.toString()}';
      debugPrint('❌ $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSpeaker(SpeakerModel speaker) async {
    _isLoading = true;
    notifyListeners();

    try {
      final speakerData = speaker.toJson();
      debugPrint('📤 Enviando speaker: $speakerData');
      final response = await apiService.createSpeaker(speakerData);
      if (response.statusCode == 201) {
        await loadSpeakers();
        return true;
      }
    } catch (e) {
      debugPrint('❌ Error completo: ${e.toString()}');
      
      // Intentar extraer el mensaje del backend
      try {
        final dioError = e as dynamic;
        if (dioError.response?.data != null) {
          debugPrint('📋 Datos del error: ${dioError.response.data}');
          final errorData = dioError.response.data;
          
          // Si hay un campo 'message' en la respuesta, usarlo
          if (errorData is Map && errorData.containsKey('message')) {
            _error = errorData['message'];
          } 
          // Si hay errores de validación específicos
          else if (errorData is Map && errorData.containsKey('data')) {
            final validationErrors = errorData['data'] as Map<String, dynamic>;
            _error = validationErrors.values.join(', ');
          } 
          // Mensaje genérico
          else {
            _error = 'Error al crear speaker';
          }
        } else {
          _error = 'Error al crear speaker';
        }
      } catch (parseError) {
        debugPrint('❌ Error al parsear: $parseError');
        _error = 'Error al crear speaker';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateSpeaker(int id, SpeakerModel speaker) async {
    _isLoading = true;
    notifyListeners();

    try {
      final speakerData = speaker.toJson();
      debugPrint('📤 Actualizando speaker: $speakerData');
      final response = await apiService.updateSpeaker(id, speakerData);
      if (response.statusCode == 200) {
        await loadSpeakers();
        return true;
      }
    } catch (e) {
      debugPrint('❌ Error completo: ${e.toString()}');
      
      // Intentar extraer el mensaje del backend
      try {
        final dioError = e as dynamic;
        if (dioError.response?.data != null) {
          debugPrint('📋 Datos del error: ${dioError.response.data}');
          final errorData = dioError.response.data;
          
          // Si hay un campo 'message' en la respuesta, usarlo
          if (errorData is Map && errorData.containsKey('message')) {
            _error = errorData['message'];
          } 
          // Si hay errores de validación específicos
          else if (errorData is Map && errorData.containsKey('data')) {
            final validationErrors = errorData['data'] as Map<String, dynamic>;
            _error = validationErrors.values.join(', ');
          } 
          // Mensaje genérico
          else {
            _error = 'Error al actualizar speaker';
          }
        } else {
          _error = 'Error al actualizar speaker';
        }
      } catch (parseError) {
        debugPrint('❌ Error al parsear: $parseError');
        _error = 'Error al actualizar speaker';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteSpeaker(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteSpeaker(id);
      if (response.statusCode == 204) {
        await loadSpeakers();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar speaker: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

