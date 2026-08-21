// ==========================================================
// Paso 11 — Validaciones y Formularios (persona_validations.dart)
// Reglas de validación en cliente según el esquema de la base de datos
// ==========================================================

class PersonaValidations {
  // Validación de Identificación (Obligatoria, máx. 50 caracteres)
  static String? validateIdentificacion(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La identificación es obligatoria.';
    }
    if (value.trim().length > 50) {
      return 'La identificación no debe exceder 50 caracteres.';
    }
    return null;
  }

  // Validación de Nombre (Obligatorio, máx. 100 caracteres)
  static String? validateNombre(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es obligatorio.';
    }
    if (value.trim().length > 100) {
      return 'El nombre no debe exceder 100 caracteres.';
    }
    return null;
  }

  // Validación de Apellido (Obligatorio, máx. 100 caracteres)
  static String? validateApellido(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El apellido es obligatorio.';
    }
    if (value.trim().length > 100) {
      return 'El apellido no debe exceder 100 caracteres.';
    }
    return null;
  }

  // Validación de Email (Obligatorio, formato válido, máx. 100 caracteres)
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo electrónico es obligatorio.';
    }
    if (value.trim().length > 100) {
      return 'El correo no debe exceder 100 caracteres.';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&'
      r"'"
      r'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingrese un correo electrónico válido (ej. usuario@dominio.com).';
    }
    return null;
  }

  // Validación de Teléfono (Opcional, máx. 20 caracteres)
  static String? validateTelefono(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      if (value.trim().length > 20) {
        return 'El teléfono no debe exceder 20 caracteres.';
      }
    }
    return null;
  }

  // Validación de Dirección (Opcional, máx. 255 caracteres)
  static String? validateDireccion(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      if (value.trim().length > 255) {
        return 'La dirección no debe exceder 255 caracteres.';
      }
    }
    return null;
  }
}
