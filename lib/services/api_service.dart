// ==========================================================
// Paso 7 — Servicios HTTP / API (api_service.dart)
// Centraliza el acceso a la API REST Node.js / PostgreSQL / Supabase
// ==========================================================

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/persona_model.dart';

class ApiService {
  // Soporte para --dart-define=API_BASE_URL o selección dinámica según plataforma
  static String get defaultBaseUrl {
    const definedUrl = String.fromEnvironment('API_BASE_URL');
    if (definedUrl.isNotEmpty) return definedUrl;
    
    if (kIsWeb) {
      return 'https://apiactividad4.onrender.com';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'https://apiactividad4.onrender.com';
  }

  final String baseUrl;
  final http.Client client;

  ApiService({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? defaultBaseUrl,
        client = client ?? http.Client();

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // 1. GET /api/personas
  Future<List<Persona>> getPersonas() async {
    final url = Uri.parse('$baseUrl/api/personas');
    try {
      final response = await client.get(url, headers: headers).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((json) => Persona.fromJson(json)).toList();
      } else {
        throw Exception(_parseErrorMessage(response));
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error al conectar con la API: $e');
    }
  }

  // 2. GET /api/personas/{id}
  Future<Persona> getPersonaById(int id) async {
    final url = Uri.parse('$baseUrl/api/personas/$id');
    try {
      final response = await client.get(url, headers: headers).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        return Persona.fromJson(body);
      } else {
        throw Exception(_parseErrorMessage(response));
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error al obtener la persona #$id: $e');
    }
  }

  // 3. POST /api/personas
  Future<Persona> createPersona(Persona persona) async {
    final url = Uri.parse('$baseUrl/api/personas');
    try {
      final response = await client
          .post(
            url,
            headers: headers,
            body: jsonEncode(persona.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        return Persona.fromJson(body);
      } else {
        throw Exception(_parseErrorMessage(response));
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error al registrar persona: $e');
    }
  }

  // 4. PUT /api/personas/{id}
  Future<Persona> updatePersona(int id, Persona persona) async {
    final url = Uri.parse('$baseUrl/api/personas/$id');
    try {
      final response = await client
          .put(
            url,
            headers: headers,
            body: jsonEncode(persona.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic body = jsonDecode(response.body);
        return Persona.fromJson(body);
      } else {
        throw Exception(_parseErrorMessage(response));
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error al actualizar la persona #$id: $e');
    }
  }

  // 5. DELETE /api/personas/{id}
  Future<bool> deletePersona(int id) async {
    final url = Uri.parse('$baseUrl/api/personas/$id');
    try {
      final response = await client.delete(url, headers: headers).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(_parseErrorMessage(response));
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error al eliminar la persona #$id: $e');
    }
  }

  // Utilidad para extraer mensaje de error en JSON devuelto por la API Node.js
  String _parseErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body.containsKey('error')) {
        return body['error'].toString();
      }
    } catch (_) {}
    return 'Error ${response.statusCode}: ${response.reasonPhrase}';
  }
}
