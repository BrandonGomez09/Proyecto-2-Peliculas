import 'package:flutter/material.dart';
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves
import 'home_page.dart';     // Aunque no lo usamos ahora, lo usará en el futuro
import 'login_page.dart';    // Importamos la pantalla Login
import 'register_page.dart'; // Importamos la pantalla Registro

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // Instancia de nuestro servicio
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    // Apenas la pantalla se carga, llamamos a nuestro verificador
    _checkRegistrationStatus();
  }

  /// Verifica si existe un usuario registrado y navega a la pantalla correspondiente
  Future<void> _checkRegistrationStatus() async {
    // 1. Simulamos un pequeño retraso (para que el splash sea visible)
    await Future.delayed(const Duration(seconds: 2));

    // 2. Leemos el email del usuario de forma segura
    final String? email = await _storageService.readSecureData(StorageKeys.userEmail);

    // 3. Tomamos la decisión
    if (email != null) {
      // ----- CASO A: SÍ hay un email guardado -----
      // Esto significa que el usuario ya se registró.
      print('Usuario registrado encontrado ($email). Navegando a Login...');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      // ----- CASO B: NO hay un email guardado -----
      // Es una instalación nueva. El usuario debe registrarse primero.
      print('Usuario no encontrado. Navegando a Registro...');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const RegisterPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Esta es una pantalla de carga muy simple
    return const Scaffold(
      backgroundColor: Colors.blueAccent, // Color de fondo
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.white, // Color del círculo de carga
            ),
            SizedBox(height: 20),
            Text(
              'Verificando datos de la app...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}