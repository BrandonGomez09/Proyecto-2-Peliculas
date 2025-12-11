import 'package:flutter/material.dart';
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves
import 'login_page.dart'; // Para el botón de Logout

// Importamos las páginas que vamos a crear (es normal que den error ahora)
import 'profile_form_page.dart';
import 'donation_form_page.dart';
import 'recipe_form_page.dart';
import 'secure_data_viewer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StorageService _storageService = StorageService();

  String _userName = 'Cargando...';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Cuando la pantalla se carga, leemos el nombre del usuario
    _loadUserData();
  }

  /// Lee el nombre del usuario desde el Secure Storage para el saludo
  Future<void> _loadUserData() async {
    final name = await _storageService.readSecureData(StorageKeys.userFullName);
    setState(() {
      _userName = name ?? 'Usuario'; // Si no hay nombre, usa 'Usuario'
      _isLoading = false;
    });
  }

  /// Cierra la sesión borrando TODOS los datos del Secure Storage
  Future<void> _logout() async {
    await _storageService.deleteAllSecureData();
    print('¡Sesión cerrada! Todos los datos seguros han sido borrados.');

    if (mounted) {
      // Regresamos al Login y borramos el historial de navegación
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (Route<dynamic> route) => false, // Esta línea borra todas las rutas anteriores
      );
    }
  }

  // --- Funciones de Navegación ---

  void _navigateTo(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú Principal (Home)'),
        backgroundColor: Colors.green,
        actions: [
          // Botón de Cerrar Sesión en la barra superior
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '¡Bienvenido, $_userName!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              const Text(
                'Formularios de Datos Sensibles:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 15),

              // Botón 1: Perfil (PII)
              ElevatedButton.icon(
                icon: const Icon(Icons.person),
                label: const Text('Editar Perfil (PII)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => _navigateTo(const ProfileFormPage()),
              ),
              const SizedBox(height: 15),

              // Botón 2: Donación (Financiero)
              ElevatedButton.icon(
                icon: const Icon(Icons.attach_money),
                label: const Text('Registrar Donación (Financiero)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => _navigateTo(const DonationFormPage()),
              ),
              const SizedBox(height: 15),

              // Botón 3: Receta (Estratégico)
              ElevatedButton.icon(
                icon: const Icon(Icons.receipt_long),
                label: const Text('Crear Receta (Estratégico)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => _navigateTo(const RecipeFormPage()),
              ),

              const SizedBox(height: 40),
              const Divider(),
              const SizedBox(height: 20),

              // Botón 4: Visor de Datos
              ElevatedButton.icon(
                icon: const Icon(Icons.shield),
                label: const Text('Ver Datos Cifrados'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () => _navigateTo(const SecureDataViewerPage()),
              ),

              const SizedBox(height: 20),

              // Botón 5: Logout
              ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar Sesión'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}