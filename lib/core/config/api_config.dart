import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String baseUrl = 'https://db-springboot.onrender.com/api';
  // Para usar con IP específica (útil para dispositivos físicos)
  static String getBaseUrlWithIp(String ip) {
    return 'http://$ip:9090/api';
  }

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

