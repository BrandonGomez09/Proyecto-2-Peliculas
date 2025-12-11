import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SecureDataViewerPage extends StatefulWidget {
  const SecureDataViewerPage({super.key});

  @override
  State<SecureDataViewerPage> createState() => _SecureDataViewerPageState();
}

class _SecureDataViewerPageState extends State<SecureDataViewerPage> {
  final StorageService _storageService = StorageService();

  // Usamos un Future para manejar la carga de datos asíncrona
  late Future<Map<String, String>> _allSecureData;

  @override
  void initState() {
    super.initState();
    // Asignamos el Future cuando la pantalla se inicia
    _loadAllData();
  }

  /// Carga todos los datos del Secure Storage
  void _loadAllData() {
    setState(() {
      _allSecureData = _storageService.readAllSecureData();
    });
  }

  /// Borra una clave específica y recarga la lista
  Future<void> _deleteKey(String key) async {
    // Pedimos confirmación antes de borrar
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Borrado'),
        content: Text('¿Estás seguro de que quieres borrar la clave "$key"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false), // Cancela
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true), // Confirma
            child: const Text('Borrar'),
          ),
        ],
      ),
    );

    if (confirmDelete == true) {
      await _storageService.deleteSecureData(key);
      print('Clave borrada: $key');
      // Recargamos los datos para actualizar la lista
      _loadAllData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visor de Datos Cifrados'),
        backgroundColor: Colors.grey[700],
        actions: [
          // Botón para recargar los datos
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar Datos',
            onPressed: _loadAllData,
          ),
        ],
      ),
      body:
      // Usamos un FutureBuilder para manejar el estado de carga del Future
      FutureBuilder<Map<String, String>>(
        future: _allSecureData,
        builder: (context, snapshot) {
          // --- ESTADO 1: Cargando ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- ESTADO 2: Error ---
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar datos: ${snapshot.error}'));
          }

          // --- ESTADO 3: Sin Datos ---
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No hay datos guardados en el almacenamiento seguro.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }

          // --- ESTADO 4: Éxito (Datos Cargados) ---
          final data = snapshot.data!;
          final keys = data.keys.toList(); // Lista de todas las claves

          return ListView.builder(
            itemCount: keys.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final value = data[key]!;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  // La "Clave" (Key)
                  title: Text(
                    key,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  // El "Valor" (Value)
                  subtitle: Text(
                    // Para la contraseña, la ocultamos. Mostramos todo lo demás.
                    key == StorageKeys.userPassword ? '********' : value,
                    style: TextStyle(
                      fontSize: 16,
                      color: key == StorageKeys.userPassword
                          ? Colors.red
                          : Colors.black87,
                    ),
                  ),
                  // Ícono basado en la categoría (¡un detalle extra!)
                  leading: Icon(_getIconForKey(key)),
                  // Botón para borrar una clave individual
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteKey(key),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Función auxiliar para mostrar un ícono bonito según la clave
  IconData _getIconForKey(String key) {
    if (key == StorageKeys.userPassword) {
      return Icons.lock;
    }
    if (key.contains('user')) {
      return Icons.person;
    }
    if (key.contains('donation')) {
      return Icons.attach_money;
    }
    if (key.contains('recipe')) {
      return Icons.receipt_long;
    }
    return Icons.vpn_key;
  }
}