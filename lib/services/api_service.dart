import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/api_config.dart';
import '../core/utils/connection_helper.dart';

class ApiService {
  late Dio _dio;

  ApiService() {
    // Mostrar información de conexión al inicializar
    ConnectionHelper.printConnectionInfo(ApiConfig.baseUrl);
    
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expirado o inválido
          SharedPreferences.getInstance().then((prefs) {
            prefs.remove('jwt_token');
            prefs.remove('user_data');
          });
        }
        
        // Log detallado del error para debugging
        if (error.type == DioExceptionType.connectionError) {
          debugPrint('❌ Error de conexión: ${error.message}');
          debugPrint('URL intentada: ${error.requestOptions.baseUrl}${error.requestOptions.path}');
          debugPrint('Base URL configurada: ${error.requestOptions.baseUrl}');
          debugPrint('');
          debugPrint('🔍 Soluciones posibles:');
          debugPrint('1. Verifica que el backend Spring Boot esté corriendo en el puerto 9090');
          debugPrint('2. Si estás en Flutter Web, verifica que CORS permita tu puerto');
          debugPrint('3. Si estás en dispositivo físico, usa la IP de tu máquina en lugar de localhost');
          debugPrint('4. Verifica que no haya firewall bloqueando la conexión');
        }
        
        return handler.next(error);
      },
    ));
  }

  // Métodos genéricos
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } catch (e) {
      rethrow;
    }
  }

  // Métodos específicos de autenticación
  Future<Response> login(String email, String password) async {
    return post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
  }) async {
    return post('/auth/register', data: {
      'firstname': firstname,
      'lastname': lastname,
      'email': email,
      'password': password,
    });
  }

  Future<Response> getCurrentUser() async {
    return get('/auth/me');
  }

  // Eventos
  Future<Response> getEvents() => get('/events');
  Future<Response> getEventById(int id) => get('/events/$id');
  Future<Response> createEvent(Map<String, dynamic> data) => post('/events', data: data);
  Future<Response> updateEvent(int id, Map<String, dynamic> data) => put('/events/$id', data: data);
  Future<Response> deleteEvent(int id) => delete('/events/$id');

  // Sesiones
  Future<Response> getSessions() => get('/sessions');
  Future<Response> getSessionById(int id) => get('/sessions/$id');
  Future<Response> getSessionsByEvent(int eventId) => get('/sessions/by-event/$eventId');
  Future<Response> getSessionsBySpeaker(int speakerId) => get('/sessions/by-speaker/$speakerId');
  Future<Response> createSession(Map<String, dynamic> data) => post('/sessions', data: data);
  Future<Response> updateSession(int id, Map<String, dynamic> data) => put('/sessions/$id', data: data);
  Future<Response> deleteSession(int id) => delete('/sessions/$id');

  // Speakers
  Future<Response> getSpeakers() => get('/speakers');
  Future<Response> getSpeakerById(int id) => get('/speakers/$id');
  Future<Response> createSpeaker(Map<String, dynamic> data) => post('/speakers', data: data);
  Future<Response> updateSpeaker(int id, Map<String, dynamic> data) => put('/speakers/$id', data: data);
  Future<Response> deleteSpeaker(int id) => delete('/speakers/$id');

  // Participantes
  Future<Response> getParticipants() => get('/participants');
  Future<Response> getParticipantById(int id) => get('/participants/$id');
  Future<Response> createParticipant(Map<String, dynamic> data) => post('/participants', data: data);
  Future<Response> updateParticipant(int id, Map<String, dynamic> data) => put('/participants/$id', data: data);
  Future<Response> deleteParticipant(int id) => delete('/participants/$id');

  // Registros
  Future<Response> getRegistrations() => get('/registrations');
  Future<Response> getRegistrationById(int id) => get('/registrations/$id');
  Future<Response> createRegistration(Map<String, dynamic> data) => post('/registrations', data: data);
  Future<Response> updateRegistration(int id, Map<String, dynamic> data) => put('/registrations/$id', data: data);
  Future<Response> deleteRegistration(int id) => delete('/registrations/$id');

  // Asistencias
  Future<Response> getAttendances() => get('/attendances');
  Future<Response> getAttendanceById(int id) => get('/attendances/$id');
  Future<Response> createAttendance(Map<String, dynamic> data) => post('/attendances', data: data);
  Future<Response> updateAttendance(int id, Map<String, dynamic> data) => put('/attendances/$id', data: data);
  Future<Response> deleteAttendance(int id) => delete('/attendances/$id');
}

