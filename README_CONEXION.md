# Guía de Configuración de Conexión

## Problema de Conexión

Si estás experimentando errores de conexión como:
```
DioException [connection error]: The connection errored: The XMLHttpRequest onError callback was called.
```

## Soluciones

### 1. Verificar que el Backend esté Corriendo

Asegúrate de que tu backend Spring Boot esté ejecutándose en el puerto 9090:

```bash
cd emsx
mvn spring-boot:run
```

O si usas un IDE, ejecuta la clase `EmsxApplication.java`.

### 2. Configuración de URL según Plataforma

La aplicación Flutter ahora detecta automáticamente la plataforma y usa la URL correcta:

- **Flutter Web**: `http://localhost:9090/api`
- **Android Emulador**: `http://10.0.2.2:9090/api`
- **iOS Simulador**: `http://localhost:9090/api`
- **Dispositivos Físicos**: Necesitas usar la IP de tu máquina

### 3. Para Dispositivos Físicos

Si estás usando un dispositivo físico (Android o iOS), necesitas:

1. **Obtener la IP de tu máquina:**
   - Windows: `ipconfig` (busca IPv4)
   - Mac/Linux: `ifconfig` o `ip addr`
   - Ejemplo: `192.168.1.100`

2. **Actualizar la URL en `api_config.dart`:**
   ```dart
   static String get baseUrl {
     // Para dispositivo físico, reemplaza con tu IP:
     return 'http://192.168.1.100:9090/api';
   }
   ```

3. **Asegúrate de que el dispositivo y la máquina estén en la misma red WiFi**

### 4. Verificar CORS

El backend ahora está configurado para permitir conexiones desde:
- `http://localhost:9090`
- `http://127.0.0.1:9090`
- `http://10.0.2.2:9090` (Android emulador)

Si necesitas agregar más orígenes, edita `CorsConfig.java` en el backend.

### 5. Firewall

Asegúrate de que el firewall de Windows/Mac no esté bloqueando el puerto 9090.

### 6. Verificar la Conexión

Puedes probar la conexión manualmente:

**Desde el navegador:**
```
http://localhost:9090/api/auth/me
```

**Desde Flutter:**
La aplicación mostrará mensajes de error más descriptivos en la consola.

### 7. Debugging

Si el problema persiste:

1. Revisa los logs del backend para ver si las peticiones están llegando
2. Revisa la consola de Flutter para ver los mensajes de error detallados
3. Verifica que la URL en `api_config.dart` sea correcta para tu plataforma
4. Asegúrate de que el backend esté accesible desde la misma red

## Configuración Actual

- **Backend URL**: Configurada automáticamente según la plataforma
- **CORS**: Permitido para localhost, 127.0.0.1 y 10.0.2.2
- **Timeout**: 30 segundos para conexión y recepción

## Notas Importantes

- En **producción**, cambia la configuración de CORS para solo permitir orígenes específicos
- Para **dispositivos físicos**, siempre usa la IP de tu máquina, no `localhost`
- Asegúrate de que el backend y Flutter estén en la misma red

