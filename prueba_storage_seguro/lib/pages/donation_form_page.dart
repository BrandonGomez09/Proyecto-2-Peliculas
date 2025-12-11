import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para filtrar y permitir solo números
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves

class DonationFormPage extends StatefulWidget {
  const DonationFormPage({super.key});

  @override
  State<DonationFormPage> createState() => _DonationFormPageState();
}

class _DonationFormPageState extends State<DonationFormPage> {
  // Controladores para los campos
  final TextEditingController _donorNameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Clave para validar el formulario
  bool _isLoading = false;
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    // Cuando la página carga, intenta leer los datos que ya existen
    _loadDonationData();
  }

  /// Carga los datos de donación existentes desde el Secure Storage
  Future<void> _loadDonationData() async {
    setState(() { _isLoading = true; });

    // Leemos cada dato del storage
    final donorName = await _storageService.readSecureData(StorageKeys.donorName);
    final amount = await _storageService.readSecureData(StorageKeys.donationAmount);

    // Asignamos los valores a los controladores
    setState(() {
      _donorNameController.text = donorName ?? '';
      _amountController.text = amount ?? '';
      _isLoading = false;
    });
  }

  /// Guarda los datos de la donación en el Secure Storage
  Future<void> _saveDonationData() async {
    if (!_formKey.currentState!.validate()) {
      return; // Si hay errores de validación, no continuamos
    }

    setState(() { _isLoading = true; });

    try {
      // Guardamos cada dato en su clave correspondiente
      await _storageService.writeSecureData(
        StorageKeys.donorName,
        _donorNameController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.donationAmount,
        _amountController.text,
      );

      print('--- ¡DONACIÓN GUARDADA! ---');
      print('Se guardaron/actualizaron los siguientes datos Financieros/PII:');
      print('${StorageKeys.donorName}: ${_donorNameController.text}');
      print('${StorageKeys.donationAmount}: ${_amountController.text}');
      print('---------------------------');

      // Mostramos un mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Donación guardada con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        // Cerramos la pantalla y volvemos al Home
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Error al guardar la donación: $e');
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
        title: const Text('Registrar Donación (Financiero)'),
        backgroundColor: Colors.orange,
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
                // CAMPO: Nombre del Donante (PII)
                TextFormField(
                  controller: _donorNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Donante (PII)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_pin),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa el nombre del donante' : null,
                ),
                const SizedBox(height: 20),

                // CAMPO: Monto (Financiero)
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Monto (Dato Financiero)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  // Teclado solo para números con decimales
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  // Filtro para permitir solo números y un punto
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa un monto';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Ingresa un número válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // Botón de Guardar
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Donación'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveDonationData,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}