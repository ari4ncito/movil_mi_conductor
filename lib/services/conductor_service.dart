import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class ConductorService {
  // =========================
  // OBTENER CONDUCTOR
  // =========================

  static Future<Map<String, dynamic>> obtenerPorUsuario(
    String usuarioId,
  ) async {
    final token = await AuthService.obtenerToken();

    final response = await ApiConfig.httpClient
        .get(
          Uri.parse(
            '${ApiConfig.baseUrl}/conductores/usuario/$usuarioId',
          ),
          headers: {
            'Content-Type': 'application/json',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.requestTimeout);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final resultado = data['data'];

      if (resultado is Map<String, dynamic>) {
        return resultado;
      }
    }

    throw Exception(
      data['message'] ?? 'No se encontró el conductor.',
    );
  }

  // =========================
  // ACTUALIZAR DISPONIBILIDAD
  // =========================

  static Future<Map<String, dynamic>> actualizarDisponibilidad(
    String conductorId,
    bool disponible,
  ) async {
    final token = await AuthService.obtenerToken();

    final response = await ApiConfig.httpClient
        .patch(
          Uri.parse(
            '${ApiConfig.baseUrl}/conductores/$conductorId/disponibilidad',
          ),
          headers: {
            'Content-Type': 'application/json',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'disponible': disponible,
          }),
        )
        .timeout(ApiConfig.requestTimeout);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final resultado = data['data'];

      if (resultado is Map<String, dynamic>) {
        return resultado;
      }
    }

    throw Exception(
      data['message'] ?? 'No se pudo actualizar la disponibilidad.',
    );
  }

  // =========================
  // ACTUALIZAR CONDUCTOR
  // =========================

  static Future<Map<String, dynamic>> actualizar(
    String conductorId,
    Map<String, dynamic> datos,
  ) async {
    final token = await AuthService.obtenerToken();

    final response = await http.put(
      Uri.parse(
        '${ApiConfig.baseUrl}/conductores/$conductorId',
      ),
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
      body: jsonEncode(datos),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final resultado = data['data'];

      if (resultado is Map<String, dynamic>) {
        return resultado;
      }
      return {};
    }

    throw Exception(
      data['message'] ?? 'No se pudo actualizar el conductor.',
    );
  }

  // =========================
  // CONVERTIR A CLIENTE
  // =========================

  static Future<Map<String, dynamic>> convertirACliente(
    String conductorId,
  ) async {
    final token = await AuthService.obtenerToken();

    final response = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/conductores/$conductorId/convertir-a-cliente',
      ),
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final resultado = data['data'];
      if (resultado is Map<String, dynamic>) {
        return resultado;
      }
      return {};
    }

    throw Exception(
      data['message'] ?? 'No se pudo convertir la cuenta a cliente.',
    );
  }
}