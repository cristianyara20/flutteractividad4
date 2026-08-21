// ==========================================================
// Paso 6 — Modelos de datos (persona_model.dart)
// Contrato de datos entre la App Flutter y la API REST Node.js
// ==========================================================

class Persona {
  final int? id;
  final String identificacion;
  final String nombre;
  final String apellido;
  final String email;
  final String? telefono;
  final String? direccion;

  Persona({
    this.id,
    required this.identificacion,
    required this.nombre,
    required this.apellido,
    required this.email,
    this.telefono,
    this.direccion,
  });

  // Fábrica para deserializar JSON recibido de la API a objeto Persona
  factory Persona.fromJson(Map<String, dynamic> json) {
    return Persona(
      id: json['id'] is int
          ? json['id'] as int
          : (json['id'] != null ? int.tryParse(json['id'].toString()) : null),
      identificacion: json['identificacion']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      apellido: json['apellido']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telefono: json['telefono']?.toString(),
      direccion: json['direccion']?.toString(),
    );
  }

  // Método para serializar objeto Persona a Map/JSON para enviar a la API
  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'identificacion': identificacion,
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'telefono': telefono,
        'direccion': direccion,
      };

  // Getter para obtener el nombre completo
  String get nombreCompleto => '$nombre $apellido';

  // Copia con modificaciones (útil para edición In-App)
  Persona copyWith({
    int? id,
    String? identificacion,
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? direccion,
  }) {
    return Persona(
      id: id ?? this.id,
      identificacion: identificacion ?? this.identificacion,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
    );
  }
}
