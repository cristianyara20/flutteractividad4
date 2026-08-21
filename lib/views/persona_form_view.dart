// ==========================================================
// Paso 9 y 11 — Vistas, Formularios y Validaciones (persona_form_view.dart)
// Formulario de creación y edición de personas con validación client-side y feedback server-side
// ==========================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/persona_controller.dart';
import '../models/persona_model.dart';
import '../validations/persona_validations.dart';

class PersonaFormView extends StatefulWidget {
  final Persona? persona;

  const PersonaFormView({super.key, this.persona});

  bool get isEditing => persona != null;

  @override
  State<PersonaFormView> createState() => _PersonaFormViewState();
}

class _PersonaFormViewState extends State<PersonaFormView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _identificacionCtrl;
  late TextEditingController _nombreCtrl;
  late TextEditingController _apellidoCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _telefonoCtrl;
  late TextEditingController _direccionCtrl;

  @override
  void initState() {
    super.initState();
    _identificacionCtrl = TextEditingController(text: widget.persona?.identificacion ?? '');
    _nombreCtrl = TextEditingController(text: widget.persona?.nombre ?? '');
    _apellidoCtrl = TextEditingController(text: widget.persona?.apellido ?? '');
    _emailCtrl = TextEditingController(text: widget.persona?.email ?? '');
    _telefonoCtrl = TextEditingController(text: widget.persona?.telefono ?? '');
    _direccionCtrl = TextEditingController(text: widget.persona?.direccion ?? '');
  }

  @override
  void dispose() {
    _identificacionCtrl.dispose();
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _direccionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PersonaController controller = Get.find<PersonaController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Persona' : 'Nueva Persona'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado del Formulario
              Text(
                widget.isEditing
                    ? 'Modificar Datos de la Persona'
                    : 'Registrar Nueva Persona en el Sistema',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Los campos marcados con (*) son obligatorios según el esquema de la base de datos.',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 24),

              // 1. Campo Identificación (*)
              TextFormField(
                controller: _identificacionCtrl,
                keyboardType: TextInputType.number,
                validator: PersonaValidations.validateIdentificacion,
                decoration: const InputDecoration(
                  labelText: 'Identificación *',
                  hintText: 'Ej. 1001',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Campo Nombre (*)
              TextFormField(
                controller: _nombreCtrl,
                textCapitalization: TextCapitalization.words,
                validator: PersonaValidations.validateNombre,
                decoration: const InputDecoration(
                  labelText: 'Nombre *',
                  hintText: 'Ej. Carlos',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Campo Apellido (*)
              TextFormField(
                controller: _apellidoCtrl,
                textCapitalization: TextCapitalization.words,
                validator: PersonaValidations.validateApellido,
                decoration: const InputDecoration(
                  labelText: 'Apellido *',
                  hintText: 'Ej. Ramírez',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 4. Campo Email (*)
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: PersonaValidations.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Correo Electrónico *',
                  hintText: 'Ej. carlos.ramirez@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 5. Campo Teléfono (Opcional)
              TextFormField(
                controller: _telefonoCtrl,
                keyboardType: TextInputType.phone,
                validator: PersonaValidations.validateTelefono,
                decoration: const InputDecoration(
                  labelText: 'Teléfono (Opcional)',
                  hintText: 'Ej. 3001111111',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 6. Campo Dirección (Opcional)
              TextFormField(
                controller: _direccionCtrl,
                validator: PersonaValidations.validateDireccion,
                decoration: const InputDecoration(
                  labelText: 'Dirección (Opcional)',
                  hintText: 'Ej. Calle 10 #5-20',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),

              // Botón Guardar / Registrar con Estado de Carga Reactivo
              Obx(() {
                return SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: controller.isLoading.value ? null : _submitForm,
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(
                      controller.isLoading.value
                          ? 'Guardando...'
                          : (widget.isEditing ? 'Actualizar Persona' : 'Guardar Persona'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // Envío y procesamiento del formulario
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final PersonaController controller = Get.find<PersonaController>();

    final personaData = Persona(
      id: widget.persona?.id,
      identificacion: _identificacionCtrl.text.trim(),
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
      direccion: _direccionCtrl.text.trim().isEmpty ? null : _direccionCtrl.text.trim(),
    );

    bool success = false;
    if (widget.isEditing && widget.persona?.id != null) {
      success = await controller.editPersona(widget.persona!.id!, personaData);
    } else {
      success = await controller.addPersona(personaData);
    }

    if (success) {
      Get.back(); // Regresa a la pantalla anterior tras guardar exitosamente
    }
  }
}
