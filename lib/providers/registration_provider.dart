import 'package:flutter/foundation.dart';
import '../models/registration_model.dart';
import '../services/api_service.dart';

class RegistrationProvider with ChangeNotifier {
  final ApiService apiService;

  List<RegistrationModel> _registrations = [];
  bool _isLoading = false;
  String? _error;

  RegistrationProvider({required this.apiService});

  List<RegistrationModel> get registrations => _registrations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRegistrations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getRegistrations();
      if (response.statusCode == 200) {
        _registrations = (response.data as List)
            .map((json) => RegistrationModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar registros: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRegistration(RegistrationModel registration) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.createRegistration(registration.toJson());
      if (response.statusCode == 201) {
        await loadRegistrations();
        return true;
      }
    } catch (e) {
      _error = 'Error al crear registro: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateRegistration(int id, RegistrationModel registration) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.updateRegistration(id, registration.toJson());
      if (response.statusCode == 200) {
        await loadRegistrations();
        return true;
      }
    } catch (e) {
      _error = 'Error al actualizar registro: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteRegistration(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteRegistration(id);
      if (response.statusCode == 204) {
        await loadRegistrations();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar registro: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

