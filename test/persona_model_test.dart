// ==========================================================
// Paso 14 — Testing (persona_model_test.dart)
// Pruebas unitarias de serialización y deserialización del modelo Persona
// ==========================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_activity_4/models/persona_model.dart';

void main() {
  group('Pruebas Unitarias del Modelo Persona', () {
    test('Debe crear un objeto Persona a partir de un Map/JSON (fromJson)', () {
      final jsonMap = {
        'id': 1,
        'identificacion': '1001',
        'nombre': 'Carlos',
        'apellido': 'Ramírez',
        'email': 'carlos.ramirez@example.com',
        'telefono': '3001111111',
        'direccion': 'Calle 10 #5-20'
      };

      final persona = Persona.fromJson(jsonMap);

      expect(persona.id, equals(1));
      expect(persona.identificacion, equals('1001'));
      expect(persona.nombre, equals('Carlos'));
      expect(persona.apellido, equals('Ramírez'));
      expect(persona.nombreCompleto, equals('Carlos Ramírez'));
      expect(persona.email, equals('carlos.ramirez@example.com'));
      expect(persona.telefono, equals('3001111111'));
      expect(persona.direccion, equals('Calle 10 #5-20'));
    });

    test('Debe convertir un objeto Persona a Map/JSON (toJson)', () {
      final persona = Persona(
        id: 2,
        identificacion: '1002',
        nombre: 'María',
        apellido: 'Gómez',
        email: 'maria.gomez@example.com',
        telefono: null,
        direccion: null,
      );

      final jsonMap = persona.toJson();

      expect(jsonMap['id'], equals(2));
      expect(jsonMap['identificacion'], equals('1002'));
      expect(jsonMap['nombre'], equals('María'));
      expect(jsonMap['apellido'], equals('Gómez'));
      expect(jsonMap['email'], equals('maria.gomez@example.com'));
      expect(jsonMap['telefono'], isNull);
      expect(jsonMap['direccion'], isNull);
    });

    test('Getter nombreCompleto debe concatenar nombre y apellido correctamente', () {
      final persona = Persona(
        identificacion: '1003',
        nombre: 'Juan',
        apellido: 'Pérez',
        email: 'juan.perez@example.com',
      );

      expect(persona.nombreCompleto, equals('Juan Pérez'));
    });
  });
}
