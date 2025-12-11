import 'package:flutter/material.dart';
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves
import 'home_page.dart'; // Importamos la página Home
import 'register_page.dart'; // Importamos la página de Registro

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controladores para leer el texto de los campos
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Clave para validar

  // Instancia de nuestro servicio
  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  /// Procesa el inicio de sesión validando contra el Secure Storage
  Future<void> _performLogin() async {
    // 1. Validamos que los campos no estén vacíos
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() { _isLoading = true; });

    try {
      // 2. Leemos los datos guardados en el Secure Storage
      final String? storedEmail = await _storageService.readSecureData(StorageKeys.userEmail);
      final String? storedPassword = await _storageService.readSecureData(StorageKeys.userPassword);

      // Datos ingresados por el usuario
      final String inputEmail = _emailController.text;
      final String inputPassword = _passwordController.text;

      // 3. Verificamos la lógica de inicio de sesión
      if (storedEmail == null || storedPassword == null) {
        // Caso 1: No hay ningún usuario registrado en el storage
        _showError('No hay ningún usuario registrado. Por favor, crea una cuenta.');
      } else if (storedEmail == inputEmail && storedPassword == inputPassword) {
        // Caso 2: ¡Éxito! Los datos coinciden
        print('--- ¡LOGIN EXITOSO! ---');
        print('Usuario ${inputEmail} autenticado correctamente.');
        print('-------------------------');
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      } else {
        // Caso 3: Los datos no coinciden
        _showError('Email o contraseña incorrectos.');
      }
    } catch (e) {
      _showError('Error al intentar iniciar sesión: $e');
    }

    setState(() { _isLoading = false; });
  }

  /// Muestra una barra de error (SnackBar)
  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Navega a la pantalla de registro
  void _navigateToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio de Sesión'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // CAMPO: Email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa tu email' : null,
                  ),
                  const SizedBox(height: 20),

                  // CAMPO: Contraseña
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    obscureText: true,
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa tu contraseña' : null,
                  ),
                  const SizedBox(height: 30),

                  // Botón de Iniciar Sesión
                  _isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Iniciar Sesión'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _performLogin,
                  ),
                  const SizedBox(height: 20),

                  // Botón para ir a Registro
                  TextButton(
                    onPressed: _navigateToRegister,
                    child: const Text(
                      '¿No tienes cuenta? Regístrate aquí',
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}