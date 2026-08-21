// ==========================================================
// Paso 8 — Controladores y Estado (persona_controller.dart)
// Lógica de presentación y gestión reactiva de estado con GetX
// ==========================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/persona_model.dart';
import '../services/api_service.dart';

class PersonaController extends GetxController {
  final ApiService apiService;

  PersonaController({ApiService? apiService})
      : apiService = apiService ?? ApiService();

  // Variables Observables (Reactividad GetX)
  final RxList<Persona> personas = <Persona>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPersonas();
  }

  // Lista filtrada reactivamente según el término de búsqueda
  List<Persona> get filteredPersonas {
    if (searchQuery.value.trim().isEmpty) {
      return personas;
    }
    final query = searchQuery.value.toLowerCase().trim();
    return personas.where((p) {
      return p.nombre.toLowerCase().contains(query) ||
          p.apellido.toLowerCase().contains(query) ||
          p.identificacion.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query);
    }).toList();
  }

  // Helper para mostrar notificaciones flotantes fiables sin conflicto con Get.back()
  void showSuccessNotification({
    required String title,
    required String message,
    required IconData icon,
    Color color = const Color(0xFF2E7D32),
  }) {
    Future.delayed(const Duration(milliseconds: 150), () {
      Get.rawSnackbar(
        titleText: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        messageText: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        snackPosition: SnackPosition.TOP,
        backgroundColor: color,
        icon: Icon(icon, color: Colors.white, size: 28),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 12,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        shouldIconPulse: true,
        snackStyle: SnackStyle.FLOATING,
      );
    });
  }

  // Helper para mostrar errores
  void showErrorNotification(String message) {
    Future.delayed(const Duration(milliseconds: 150), () {
      Get.rawSnackbar(
        titleText: const Text(
          '⚠️ Error',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        messageText: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFD32F2F),
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white, size: 28),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 12,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        shouldIconPulse: true,
        snackStyle: SnackStyle.FLOATING,
      );
    });
  }

  // 1. Cargar lista completa de personas desde la API
  Future<void> fetchPersonas() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final list = await apiService.getPersonas();
      personas.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      showErrorNotification(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // 2. Crear nueva persona (Notificación de Registro)
  Future<bool> addPersona(Persona persona) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final newPersona = await apiService.createPersona(persona);
      personas.add(newPersona);
      
      // 🔔 Notificación de Registro Exitoso
      showSuccessNotification(
        title: '🎉 ¡Usuario Registrado!',
        message: 'El usuario "${newPersona.nombreCompleto}" (Doc: ${newPersona.identificacion}) ha sido registrado exitosamente.',
        icon: Icons.person_add_alt_1_rounded,
        color: const Color(0xFF2E7D32),
      );
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      showErrorNotification(errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // 3. Actualizar persona existente (Notificación de Edición)
  Future<bool> editPersona(int id, Persona persona) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final updated = await apiService.updatePersona(id, persona);
      final index = personas.indexWhere((p) => p.id == id);
      if (index != -1) {
        personas[index] = updated;
      }
      
      // 🔔 Notificación de Actualización
      showSuccessNotification(
        title: '✏️ ¡Usuario Actualizado!',
        message: 'Los datos de "${updated.nombreCompleto}" se actualizaron correctamente.',
        icon: Icons.edit_note_rounded,
        color: const Color(0xFF0277BD),
      );
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      showErrorNotification(errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // 4. Eliminar persona (Notificación de Eliminación)
  Future<bool> removePersona(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final personaToDelete = personas.firstWhereOrNull((p) => p.id == id);
      final nombre = personaToDelete?.nombreCompleto ?? 'con ID #$id';

      final success = await apiService.deletePersona(id);
      if (success) {
        personas.removeWhere((p) => p.id == id);
        
        // 🔔 Notificación de Eliminación
        showSuccessNotification(
          title: '🗑️ ¡Usuario Eliminado!',
          message: 'El usuario "$nombre" fue eliminado del sistema exitosamente.',
          icon: Icons.delete_sweep_rounded,
          color: const Color(0xFFC62828),
        );
        return true;
      }
      return false;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      showErrorNotification(errorMessage.value);
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
