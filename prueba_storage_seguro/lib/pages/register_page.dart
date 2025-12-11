import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controladores para los campos de texto
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  /// Procesa el registro y guarda los datos en el Secure Storage
  Future<void> _performRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() { _isLoading = true; });

    // 2. Usamos nuestro StorageService para escribir cada dato sensible
    try {
      await _storageService.writeSecureData(
        StorageKeys.userFullName,
        _nameController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.userEmail,
        _emailController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.userPassword,
        _passwordController.text,
      );

      print('--- ¡REGISTRO EXITOSO! ---');
      print('Se guardaron los siguientes datos en Secure Storage:');
      print('${StorageKeys.userFullName}: ${_nameController.text}');
      print('${StorageKeys.userEmail}: ${_emailController.text}');
      print('${StorageKeys.userPassword}: [PROTEGIDO]');
      print('---------------------------------');

      // 3. Mostramos un mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Usuario registrado con éxito! Ahora puedes iniciar sesión.'),
            backgroundColor: Colors.green,
          ),
        );
        // 4. Navegamos a la pantalla de Login (reemplazando esta)
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } catch (e) {
      // Manejo de cualquier error durante el guardado
      print('Error durante el registro: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al registrar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Nueva Cuenta'),
        backgroundColor: Colors.purple,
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
                  // CAMPO: Nombre Completo (PII)
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre Completo (PII)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa tu nombre' : null,
                  ),
                  const SizedBox(height: 20),

                  // CAMPO: Email (PII)
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email (PII)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa tu email' : null,
                  ),
                  const SizedBox(height: 20),

                  // CAMPO: Contraseña (Credencial Secreta)
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña (Secreta)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    obscureText: true,
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Ingresa tu contraseña' : null,
                  ),
                  const SizedBox(height: 30),

                  // Botón de Registro
                  _isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                    icon: const Icon(Icons.person_add),
                    label: const Text('Crear Cuenta'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _performRegistration,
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