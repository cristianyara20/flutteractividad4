// ==========================================================
// Paso 9 — Vistas y Pantallas (persona_list_view.dart)
// Pantalla de listado reactivo de personas con filtrado y refresco
// ==========================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/persona_controller.dart';
import '../widgets/persona_card.dart';
import 'persona_detail_view.dart';
import 'persona_form_view.dart';

class PersonaListView extends StatelessWidget {
  const PersonaListView({super.key});

  @override
  Widget build(BuildContext context) {
    // Inyección / recuperación del controlador de estado GetX
    final PersonaController controller = Get.find<PersonaController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listado de Personas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refrescar Lista',
            onPressed: () => controller.fetchPersonas(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de Búsqueda Reactivo (Reto Práctico de la Guía)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => controller.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, identificación o email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => controller.searchQuery.value = '',
                      )
                    : const SizedBox.shrink()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          // Cuerpo Reactivo con Obx
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.personas.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Cargando personas desde la API...'),
                    ],
                  ),
                );
              }

              final list = controller.filteredPersonas;

              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_search_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'No se encontraron personas con ese criterio.'
                            : 'No hay personas registradas.',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => controller.fetchPersonas(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar / Refrescar'),
                      )
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchPersonas(),
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final persona = list[index];
                    return PersonaCard(
                      persona: persona,
                      onTap: () => Get.to(() => PersonaDetailView(persona: persona)),
                      onEdit: () => Get.to(() => PersonaFormView(persona: persona)),
                      onDelete: () => _confirmDelete(context, controller, persona),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),

      // Botón flotante para registrar nueva persona
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const PersonaFormView()),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Persona'),
      ),
    );
  }

  // Diálogo de confirmación para eliminación
  void _confirmDelete(BuildContext context, PersonaController controller, persona) {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text(
          '¿Está seguro de eliminar a ${persona.nombreCompleto}? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Get.back();
              if (persona.id != null) {
                await controller.removePersona(persona.id!);
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
