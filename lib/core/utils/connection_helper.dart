import 'package:flutter/foundation.dart';

/// Helper para verificar y diagnosticar problemas de conexión
class ConnectionHelper {
  /// Muestra información de diagnóstico de conexión
  static void printConnectionInfo(String baseUrl) {
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('📡 Información de Conexión');
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    debugPrint('Base URL: $baseUrl');
    debugPrint('Plataforma: ${kIsWeb ? "Web" : "Mobile"}');
    if (kIsWeb) {
      debugPrint('⚠️  Flutter Web detectado');
      debugPrint('   Asegúrate de que CORS permita tu puerto');
      debugPrint('   El backend debe permitir: http://localhost:*');
    }
    debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  /// Verifica si la URL parece correcta
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && uri.hasAuthority;
    } catch (e) {
      return false;
    }
  }
}

