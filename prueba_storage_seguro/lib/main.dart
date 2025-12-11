import 'package:flutter/material.dart';
import 'pages/splash_page.dart'; // Importamos nuestra pantalla de carga (Splash)

void main() {
  // Asegura que los bindings de Flutter estén listos antes de ejecutar la app
  WidgetsFlutterBinding.ensureInitialized();

  // Ejecuta la aplicación
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prueba Storage Seguro',
      debugShowCheckedModeBanner: false, // Quita la banda de "Debug"
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // ----- ¡Este es el punto clave! -----
      // Le decimos a la app que SIEMPRE arranque en la SplashPage.
      // La SplashPage se encargará de decidir si ir al Login o al Home.
      home: const SplashPage(),
    );
  }
}