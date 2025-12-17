import 'package:flutter/foundation.dart';
import '../models/participant_model.dart';
import '../services/api_service.dart';

class ParticipantProvider with ChangeNotifier {
  final ApiService apiService;

  List<ParticipantModel> _participants = [];
  bool _isLoading = false;
  String? _error;

  ParticipantProvider({required this.apiService});

  List<ParticipantModel> get participants => _participants;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadParticipants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getParticipants();
      if (response.statusCode == 200) {
        _participants = (response.data as List)
            .map((json) => ParticipantModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar participantes: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createParticipant(ParticipantModel participant) async {
    _isLoading = true;
    notifyListeners();

    try {
      final participantData = participant.toJson();
      debugPrint('📤 Enviando participante: $participantData');
      final response = await apiService.createParticipant(participantData);
      if (response.statusCode == 201) {
        await loadParticipants();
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
            _error = 'Error al crear participante';
          }
        } else {
          _error = 'Error al crear participante';
        }
      } catch (parseError) {
        debugPrint('❌ Error al parsear: $parseError');
        _error = 'Error al crear participante';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateParticipant(int id, ParticipantModel participant) async {
    _isLoading = true;
    notifyListeners();

    try {
      final participantData = participant.toJson();
      debugPrint('📤 Actualizando participante: $participantData');
      final response = await apiService.updateParticipant(id, participantData);
      if (response.statusCode == 200) {
        await loadParticipants();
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
            _error = 'Error al actualizar participante';
          }
        } else {
          _error = 'Error al actualizar participante';
        }
      } catch (parseError) {
        debugPrint('❌ Error al parsear: $parseError');
        _error = 'Error al actualizar participante';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteParticipant(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteParticipant(id);
      if (response.statusCode == 204) {
        await loadParticipants();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar participante: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

