import 'package:flutter/foundation.dart';
import '../models/attendance_model.dart';
import '../services/api_service.dart';

class AttendanceProvider with ChangeNotifier {
  final ApiService apiService;

  List<AttendanceModel> _attendances = [];
  bool _isLoading = false;
  String? _error;

  AttendanceProvider({required this.apiService});

  List<AttendanceModel> get attendances => _attendances;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAttendances() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiService.getAttendances();
      if (response.statusCode == 200) {
        _attendances = (response.data as List)
            .map((json) => AttendanceModel.fromJson(json))
            .toList();
        _error = null;
      }
    } catch (e) {
      _error = 'Error al cargar asistencias: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAttendance(AttendanceModel attendance) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.createAttendance(attendance.toJson());
      if (response.statusCode == 201) {
        await loadAttendances();
        return true;
      }
    } catch (e) {
      _error = 'Error al crear asistencia: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> updateAttendance(int id, AttendanceModel attendance) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.updateAttendance(id, attendance.toJson());
      if (response.statusCode == 200) {
        await loadAttendances();
        return true;
      }
    } catch (e) {
      _error = 'Error al actualizar asistencia: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteAttendance(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.deleteAttendance(id);
      if (response.statusCode == 204) {
        await loadAttendances();
        return true;
      }
    } catch (e) {
      _error = 'Error al eliminar asistencia: ${e.toString()}';
      debugPrint(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}

