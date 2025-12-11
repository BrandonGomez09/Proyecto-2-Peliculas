import 'package:flutter/material.dart';
import '../services/storage_service.dart'; // Importamos nuestro servicio y claves

class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({super.key});

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  final TextEditingController _recipeNameController = TextEditingController();
  final TextEditingController _recipeDescController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Clave para validar el formulario
  bool _isLoading = false;
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadRecipeData();
  }

  /// Carga los datos de la receta existentes desde el Secure Storage
  Future<void> _loadRecipeData() async {
    setState(() { _isLoading = true; });

    // Leemos cada dato del storage
    final recipeName = await _storageService.readSecureData(StorageKeys.recipeName);
    final recipeDesc = await _storageService.readSecureData(StorageKeys.recipeDescription);

    // Asignamos los valores a los controladores
    setState(() {
      _recipeNameController.text = recipeName ?? '';
      _recipeDescController.text = recipeDesc ?? '';
      _isLoading = false;
    });
  }

  /// Guarda los datos de la receta en el Secure Storage
  Future<void> _saveRecipeData() async {
    if (!_formKey.currentState!.validate()) {
      return; // Si hay errores de validación, no continuamos
    }

    setState(() { _isLoading = true; });

    try {
      await _storageService.writeSecureData(
        StorageKeys.recipeName,
        _recipeNameController.text,
      );
      await _storageService.writeSecureData(
        StorageKeys.recipeDescription,
        _recipeDescController.text,
      );

      print('--- ¡RECETA GUARDADA! ---');
      print('Se guardaron/actualizaron los siguientes datos Estratégicos:');
      print('${StorageKeys.recipeName}: ${_recipeNameController.text}');
      print('${StorageKeys.recipeDescription}: ${_recipeDescController.text}');
      print('---------------------------');

      // Mostramos un mensaje de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Receta guardada con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
        // Cerramos la pantalla y volvemos al Home
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Error al guardar la receta: $e');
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
        title: const Text('Crear Receta (Estratégico)'),
        backgroundColor: Colors.teal,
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
                // CAMPO: Nombre de la Receta (Estratégico)
                TextFormField(
                  controller: _recipeNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la Receta (Estratégico)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.receipt_long),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa el nombre de la receta' : null,
                ),
                const SizedBox(height: 20),

                // CAMPO: Descripción/Pasos (Estratégico)
                TextFormField(
                  controller: _recipeDescController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción / Pasos (Estratégico)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.list_alt),
                  ),
                  maxLines: 5, // Campo de texto más grande
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Ingresa la descripción' : null,
                ),
                const SizedBox(height: 30),

                // Botón de Guardar
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Receta'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveRecipeData,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}