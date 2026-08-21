// ==========================================================
// Paso 9 — Vistas y Pantallas (persona_detail_view.dart)
// Pantalla con el detalle completo de la información de una persona
// ==========================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/persona_controller.dart';
import '../models/persona_model.dart';
import 'persona_form_view.dart';

class PersonaDetailView extends StatelessWidget {
  final Persona persona;

  const PersonaDetailView({super.key, required this.persona});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final PersonaController controller = Get.find<PersonaController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(persona.nombreCompleto),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar Persona',
            onPressed: () => Get.off(() => PersonaFormView(persona: persona)),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            tooltip: 'Eliminar Persona',
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Confirmar Eliminación'),
                  content: Text('¿Desea eliminar a ${persona.nombreCompleto}?'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () async {
                        Get.back(); // Cierra el diálogo
                        if (persona.id != null) {
                          final success = await controller.removePersona(persona.id!);
                          if (success) {
                            Get.back(); // Regresa a la lista
                          }
                        }
                      },
                      child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Cabecera con Avatar grande
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      persona.nombre.isNotEmpty ? persona.nombre[0].toUpperCase() : 'P',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    persona.nombreCompleto,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (persona.id != null)
                    Text(
                      'ID Interno Base de Datos: #${persona.id}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Card contenedora de detalles
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildDetailItem(
                      icon: Icons.badge_outlined,
                      title: 'Identificación / Documento',
                      value: persona.identificacion,
                    ),
                    const Divider(),
                    _buildDetailItem(
                      icon: Icons.email_outlined,
                      title: 'Correo Electrónico',
                      value: persona.email,
                    ),
                    const Divider(),
                    _buildDetailItem(
                      icon: Icons.phone_outlined,
                      title: 'Teléfono',
                      value: persona.telefono?.isNotEmpty == true
                          ? persona.telefono!
                          : 'No especificado',
                    ),
                    const Divider(),
                    _buildDetailItem(
                      icon: Icons.location_on_outlined,
                      title: 'Dirección',
                      value: persona.direccion?.isNotEmpty == true
                          ? persona.direccion!
                          : 'No especificada',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
