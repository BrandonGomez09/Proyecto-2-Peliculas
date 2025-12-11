import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Un servicio centralizado para interactuar con el almacenamiento seguro del dispositivo.
/// Utiliza flutter_secure_storage para guardar, leer y borrar datos
/// de forma cifrada, usando el Keychain (iOS) y Keystore (Android).
class StorageService {
  // 1. Instancia privada y única (Singleton) del storage.
  final _storage = const FlutterSecureStorage();

  // --- MÉTODOS PÚBLICOS GENÉRICOS ---

  /// Escribe un valor en el almacenamiento seguro asociado a una clave.
  ///
  /// [key]: La clave única (ej. "user_email", "user_password")
  /// [value]: El dato sensible que se quiere guardar.
  Future<void> writeSecureData(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      print('Error al escribir en Secure Storage: $e');
    }
  }

  /// Lee un valor del almacenamiento seguro usando su clave.
  ///
  /// [key]: La clave del dato que se quiere leer.
  /// Retorna el valor (String) si existe, o null si no se encuentra.
  Future<String?> readSecureData(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      print('Error al leer de Secure Storage: $e');
      return null;
    }
  }

  /// Borra un valor específico del almacenamiento seguro.
  ///
  /// [key]: La clave del dato que se quiere borrar.
  Future<void> deleteSecureData(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      print('Error al borrar de Secure Storage: $e');
    }
  }

  /// Lee TODOS los valores guardados en el almacenamiento seguro.
  ///
  /// Útil para depuración o para vistas de administrador.
  /// Retorna un Map<String, String> con todas las claves y valores.
  Future<Map<String, String>> readAllSecureData() async {
    try {
      return await _storage.readAll();
    } catch (e) {
      print('Error al leer todo de Secure Storage: $e');
      return {}; // Retorna un mapa vacío en caso de error
    }
  }

  /// Borra TODOS los datos del almacenamiento seguro.
  ///
  /// Ideal para la función de "Cerrar Sesión" o "Restablecer App".
  Future<void> deleteAllSecureData() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      print('Error al borrar todo de Secure Storage: $e');
    }
  }
}

/// ----- CLAVES DE ALMACENAMIENTO -----
///
/// Para evitar errores de escritura, definimos todas las claves que
/// usaremos en la app como constantes globales.
/// Estas claves coinciden con los datos sensibles de nuestro reporte.
class StorageKeys {
  // Categoría 1: PII (del formulario de perfil y registro)
  static const String userFullName = 'user_full_name';
  static const String userEmail = 'user_email';
  static const String userPhone = 'user_phone';
  static const String userStreetAddress = 'user_street_address';
  static const String userPostalCode = 'user_postal_code';

  // Categoría 2: Credenciales (del formulario de registro)
  static const String userPassword = 'user_password'; // Para este ejercicio, guardaremos la pass

  // Categoría 3: Financieros (del formulario de donación)
  static const String donorName = 'donor_name';
  static const String donationAmount = 'donation_amount';

  // Categoría 4: Estratégicos (del formulario de receta)
  static const String recipeName = 'recipe_name';
  static const String recipeDescription = 'recipe_description';

  static const String isAuthenticated = 'is_authenticated';
}