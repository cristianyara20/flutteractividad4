// ==========================================================
// Paso 3 — Punto de entrada de la app (main.dart)
// Configuración global, temas, rutas e inyección de dependencias GetX
// ==========================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/persona_controller.dart';
import 'views/home_view.dart';
import 'views/persona_list_view.dart';
import 'views/persona_form_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Paso 3 & 8 — Inyección de dependencias global con GetX (Get.put)
  Get.put(PersonaController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CRUD Personas - Flutter & GetX',
      debugShowCheckedModeBanner: false,
      
      // Tema Moderno de UI
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066CC), // Azul elegante CEET/SENA
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 2,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0066CC),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,

      // Pantalla inicial y rutas globales
      home: const HomeView(),
      getPages: [
        GetPage(name: '/', page: () => const HomeView()),
        GetPage(name: '/personas', page: () => const PersonaListView()),
        GetPage(name: '/nueva-persona', page: () => const PersonaFormView()),
      ],
    );
  }
}
