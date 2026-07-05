import 'package:flutter/material.dart';
import 'package:flutter_application_1/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Forzamos a que la aplicación inicie obligatoriamente en Modo Claro
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode, // Controla dinámicamente cuál tema usar

      
      // === CONFIGURACIÓN DEL MODO CLARO ===
      theme: ThemeData(
        useMaterial3: true,
        brightness:
            Brightness.light, // Fuerza los componentes internos a modo claro
        scaffoldBackgroundColor: const Color(
          0xFF8ECAE6,
        ), // El hermoso color azul cielo fijo
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF023047),
          foregroundColor: Colors.white,
        ),
      ),

      // === CONFIGURACIÓN DEL MODO OSCURO ===
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness:
            Brightness.dark, // Fuerza los componentes internos a modo noche
        scaffoldBackgroundColor: const Color(0xFF121212), // Fondo oscuro
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F1F1F),
          foregroundColor: Colors.white,
        ),
      ),

      home: HomePage(onThemeToggle: toggleTheme),
    );
  }
}
