import 'dart:io';
import 'package:flutter/foundation.dart';

// Nota: NetworkInterface requiere el paquete dart:io que solo está disponible en plataformas nativas

class NetworkHelper {
  /// Obtiene la IP local de la máquina (útil para dispositivos físicos)
  static Future<String?> getLocalIp() async {
    if (kIsWeb) {
      return null; // En web no es necesario
    }

    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && 
              !addr.isLoopback && 
              addr.address.startsWith('192.168.')) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error al obtener IP local: $e');
    }
    return null;
  }

  /// Verifica si hay conexión a internet
  static Future<bool> checkConnection(String url) async {
    try {
      final result = await InternetAddress.lookup(
        Uri.parse(url).host,
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}

