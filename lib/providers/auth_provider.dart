import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService apiService;
  final SharedPreferences prefs;

  bool _isAuthenticated = false;
  UserModel? _currentUser;
  String? _token;

  String? _lastError;
  String? get lastError => _lastError;

  AuthProvider({required this.apiService, required this.prefs}) {
    _loadAuthState();
  }

  bool get isAuthenticated => _isAuthenticated;
  UserModel? get currentUser => _currentUser;
  String? get token => _token;

  void _loadAuthState() {
    _token = prefs.getString('jwt_token');
    final userJson = prefs.getString('user_data');
    if (_token != null && userJson != null) {
      try {
        _isAuthenticated = true;
        final userData = jsonDecode(userJson) as Map<String, dynamic>;
        _currentUser = UserModel.fromJson(userData);
        notifyListeners();
      } catch (e) {
        debugPrint('Error al cargar datos de usuario: $e');
        _token = null;
        _isAuthenticated = false;
      }
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await apiService.login(email, password);
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data);
        _token = authResponse.token;
        _isAuthenticated = true;
        _currentUser = UserModel(
          id: authResponse.userId,
          email: authResponse.email,
          firstname: authResponse.firstname,
          lastname: authResponse.lastname,
          role: authResponse.role,
        );

        await prefs.setString('jwt_token', _token!);
        await prefs.setString('user_data', jsonEncode({
          'id': _currentUser!.id,
          'email': _currentUser!.email,
          'firstname': _currentUser!.firstname,
          'lastname': _currentUser!.lastname,
          'role': _currentUser!.role,
        }));

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error en login: $e');
      return false;
    }
  }

  Future<bool> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
  }) async {
    try {
      _lastError = null;
      final response = await apiService.register(
        firstname: firstname,
        lastname: lastname,
        email: email,
        password: password,
      );
      
      if (response.statusCode == 200) {
        // ✅ NO guardar el token ni iniciar sesión automáticamente
        // Solo retornar éxito para que el usuario inicie sesión manualmente
        return true;
      }
      _lastError = 'Error al crear la cuenta';
      return false;
    } catch (e) {
      debugPrint('Error en registro: $e');
      // Extraer mensaje de error del backend
      if (e.toString().contains('El email ya está registrado')) {
        _lastError = 'Este email ya está registrado. Intenta con otro.';
      } else {
        _lastError = 'Error al crear la cuenta. Verifica tu conexión.';
      }
      return false;
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _currentUser = null;
    _token = null;
    await prefs.remove('jwt_token');
    await prefs.remove('user_data');
    notifyListeners();
  }

  Future<void> loadCurrentUser() async {
    try {
      final response = await apiService.getCurrentUser();
      if (response.statusCode == 200) {
        _currentUser = UserModel.fromJson(response.data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error al cargar usuario: $e');
    }
  }
}

