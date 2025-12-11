import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para filtrar números de teléfono
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  // Controladores para los campos de texto
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Cuando la página carga, intenta leer los datos que ya existen
    _loadProfileData();
  }

  /// Carga los datos PII existentes desde el Secure Storage
  Future<void> _loadProfileData() async {
    setState(() { _isLoading = true; });

    // Leemos cada dato del storage
    final phone = await _storageService.readSecureData(StorageKeys.userPhone);
    final address = await _storageService.readSecureData(StorageKeys.userStreetAddress);
    final postalCode = await _storageService.readSecureData(StorageKeys.userPostalCode);

    // Asignamos los valores a los controladores para que aparezcan en los campos
    setState(() {
      _phoneController.text = phone ?? '';
      _addressController.text = address ?? '';
      _postalCodeController.text = postalCode ?? '';
      _isLoading = false;
    });
  }

  /// Guarda los datos PII actualizados en el Secure Storage
  Future<void> _saveProfileData() async {
    if (!_formKey.currentState!.validate()) {
      return; // Si hay errores de validación, no continuamos
    }

    setState(() { _isLoading = true; });

    try {
      // Guardamos cada dato PII en su clave correspondiente
      await _storageService.writeSecureData(
        StorageKeys.userPhone,
        _phoneController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.userStreetAddress,
        _addressController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.userPostalCode,
        _postalCodeController.text,
      );

      print('--- ¡PERFIL GUARDADO! ---');
      print('Se guardaron/actualizaron los siguientes datos PII:');
      print('${StorageKeys.userPhone}: ${_phoneController.text}');
      print('${StorageKeys.userStreetAddress}: ${_addressController.text}');
      print('${StorageKeys.userPostalCode}: ${_postalCodeController.text}');
      print('---------------------------');

      // Mostramos un mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Datos del perfil guardados con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        // Cerramos la pantalla y volvemos al Home
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Error al guardar el perfil: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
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
        title: const Text('Editar Perfil (PII)'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // CAMPO: Teléfono (PII)
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono (PII)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Solo números
                    LengthLimitingTextInputFormatter(10), // Máx 10 dígitos
                  ],
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa tu teléfono' : null,
                ),
                const SizedBox(height: 20),

                // CAMPO: Dirección (PII)
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Dirección (PII)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa tu dirección' : null,
                ),
                const SizedBox(height: 20),

                // CAMPO: Código Postal (PII)
                TextFormField(
                  controller: _postalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Código Postal (PII)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.map),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Solo números
                    LengthLimitingTextInputFormatter(5), // Máx 5 dígitos
                  ],
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa tu código postal' : null,
                ),
                const SizedBox(height: 30),

                // Botón de Guardar
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Perfil'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveProfileData,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}