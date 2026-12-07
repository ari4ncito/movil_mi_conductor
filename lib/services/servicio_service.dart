import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'cloudinary_service.dart';
import 'http_client.dart';

class FotoEvidenciaVehiculo {
  final String id;
  final String url;
  final String tipo; // INICIAL | ENTREGA
  final String angulo; // FRONTAL | TRASERA | LATERAL_IZQUIERDA | LATERAL_DERECHA | OTRO
  final String etiqueta;
  final DateTime? fechaHora;

  const FotoEvidenciaVehiculo({
    required this.id,
    required this.url,
    required this.tipo,
    required this.angulo,
    required this.etiqueta,
    this.fechaHora,
  });

  static const List<String> angulosOrden = [
    'FRONTAL',
    'TRASERA',
    'LATERAL_IZQUIERDA',
    'LATERAL_DERECHA',
  ];

  static String etiquetaDesdeAngulo(String? angulo, {int indice = -1}) {
    final norm = (angulo ?? '').trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
    switch (norm) {
      case 'FRONTAL':
      case 'FRONT':
        return 'Frontal';
      case 'TRASERA':
      case 'BACK':
        return 'Trasera';
      case 'LATERAL_IZQUIERDA':
      case 'LATERAL_IZQUIERDO':
      case 'LEFT':
        return 'Lateral izquierda';
      case 'LATERAL_DERECHA':
      case 'LATERAL_DERECHO':
      case 'RIGHT':
        return 'Lateral derecha';
      default:
        if (indice >= 0 && indice < angulosOrden.length) {
          return etiquetaDesdeAngulo(angulosOrden[indice]);
        }
        return 'Evidencia';
    }
  }

  factory FotoEvidenciaVehiculo.fromJson(
    Map<String, dynamic> json, {
    String tipoFallback = 'INICIAL',
    int indice = -1,
  }) {
    final url = (json['url'] ?? '').toString().trim();
    final anguloRaw = (json['angulo'] ?? '').toString().trim().toUpperCase();
    final angulo = anguloRaw.isNotEmpty && anguloRaw != 'OTRO'
        ? anguloRaw
        : (indice >= 0 && indice < angulosOrden.length ? angulosOrden[indice] : 'OTRO');
    final etiquetaRaw = (json['etiqueta'] ?? '').toString().trim();
    final etiqueta = etiquetaRaw.isNotEmpty
        ? etiquetaRaw
        : etiquetaDesdeAngulo(angulo, indice: indice);
    final rawDate = json['fechaHora'] ?? json['tomadaEn'] ?? json['createdAt'];

    return FotoEvidenciaVehiculo(
      id: (json['id'] ?? json['_id'] ?? '${tipoFallback.toLowerCase()}_$indice').toString(),
      url: url,
      tipo: (json['tipo'] ?? tipoFallback).toString().toUpperCase(),
      angulo: angulo,
      etiqueta: etiqueta,
      fechaHora: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
    );
  }
}

class EvidenciasServicio {
  final String? servicioId;
  final String? solicitudId;
  final String? estadoSolicitud;
  final String? estadoServicio;
  final List<FotoEvidenciaVehiculo> fotosInicio;
  final List<FotoEvidenciaVehiculo> fotosEntrega;

  const EvidenciasServicio({
    this.servicioId,
    this.solicitudId,
    this.estadoSolicitud,
    this.estadoServicio,
    this.fotosInicio = const [],
    this.fotosEntrega = const [],
  });

  bool get estaFinalizado {
    final estSol = (estadoSolicitud ?? '').toUpperCase();
    final estServ = (estadoServicio ?? '').toUpperCase();
    return estServ == 'FINALIZADO' ||
        estSol == 'COMPLETADO' ||
        estSol == 'COMPLETADA' ||
        estSol == 'FINALIZADO' ||
        estSol == 'FINALIZADA';
  }

  factory EvidenciasServicio.fromJson(Map<String, dynamic> json) {
    List<FotoEvidenciaVehiculo> parseList(dynamic raw, String tipo) {
      if (raw is! List) return const [];
      final out = <FotoEvidenciaVehiculo>[];
      for (int i = 0; i < raw.length; i++) {
        final item = raw[i];
        if (item is Map) {
          final foto = FotoEvidenciaVehiculo.fromJson(
            Map<String, dynamic>.from(item),
            tipoFallback: tipo,
            indice: i,
          );
          if (foto.url.isNotEmpty) out.add(foto);
        } else if (item is String && item.trim().isNotEmpty) {
          final ang = i < FotoEvidenciaVehiculo.angulosOrden.length
              ? FotoEvidenciaVehiculo.angulosOrden[i]
              : 'OTRO';
          out.add(
            FotoEvidenciaVehiculo(
              id: '${tipo.toLowerCase()}_$i',
              url: item.trim(),
              tipo: tipo,
              angulo: ang,
              etiqueta: FotoEvidenciaVehiculo.etiquetaDesdeAngulo(ang, indice: i),
            ),
          );
        }
      }
      return out;
    }

    return EvidenciasServicio(
      servicioId: json['servicioId']?.toString() ?? json['_id']?.toString(),
      solicitudId: json['solicitudId']?.toString(),
      estadoSolicitud: json['estadoSolicitud']?.toString(),
      estadoServicio: json['estadoServicio']?.toString() ?? json['estado']?.toString(),
      fotosInicio: parseList(json['fotosInicio'] ?? json['fotosIniciales'], 'INICIAL'),
      fotosEntrega: parseList(json['fotosEntrega'], 'ENTREGA'),
    );
  }
}

class ServicioService {
  final ApiHttpClient client;

  ServicioService({ApiHttpClient? client})
      : client = client ?? ApiHttpClient();

  /// Obtener el servicio asociado a una solicitud
  Future<Map<String, dynamic>?> obtenerPorSolicitud(String solicitudId) async {
    try {
      final res = await client.get('/servicios/solicitud/$solicitudId');
      if (res is Map<String, dynamic>) {
        return res;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Obtener las evidencias fotográficas estructuradas (inicio y entrega)
  /// validando pertenencia en el backend.
  Future<EvidenciasServicio> obtenerEvidenciasPorSolicitud(
    String solicitudId, {
    String? estadoSolicitudFallback,
  }) async {
    try {
      final res = await client.get('/servicios/solicitud/$solicitudId/evidencias');
      if (res is Map) {
        return EvidenciasServicio.fromJson(Map<String, dynamic>.from(res));
      }
      return EvidenciasServicio(
        solicitudId: solicitudId,
        estadoSolicitud: estadoSolicitudFallback,
      );
    } on ApiException catch (err) {
      // Nunca ocultar errores de permisos o autenticación
      if (err.statusCode == 401 || err.statusCode == 403) {
        rethrow;
      }
      // Respaldo solo si el servidor aún no expone la ruta nueva (404 de ruta)
      if (err.statusCode == 404 &&
          err.message.toLowerCase().contains('ruta')) {
        final legacy = await obtenerPorSolicitud(solicitudId);
        if (legacy != null) {
          return EvidenciasServicio.fromJson({
            ...legacy,
            'solicitudId': solicitudId,
            'estadoSolicitud': estadoSolicitudFallback,
          });
        }
      }
      rethrow;
    }
  }

  /// Obtener el servicio por su ID
  Future<Map<String, dynamic>?> obtenerPorId(String servicioId) async {
    final res = await client.get('/servicios/$servicioId');
    if (res is Map<String, dynamic>) {
      return res;
    }
    return null;
  }

  /// Subir evidencias / imágenes del vehículo directamente a Cloudinary
  /// y asociarlas al servicio en el backend en MongoDB.
  Future<Map<String, dynamic>> subirImagenes({
    required String servicioId,
    required List<XFile> archivos,
    String? tipo,
    List<String>? angulos,
    List<String>? fechasCaptura,
  }) async {
    if (archivos.isEmpty) {
      return {'imagenes': <String>[]};
    }

    // 1. Subida directa a Cloudinary (mediante preset unsigned 'reportes')
    final urls = await CloudinaryService.subirMultiplesImagenes(
      archivos,
      folder: 'servicios/evidencias',
    );

    // 2. Asociar las URLs seguras de Cloudinary al servicio en el backend
    Map<String, dynamic> resultado = {
      'imagenes': urls,
      'fotos': urls,
    };

    if (servicioId.isNotEmpty) {
      try {
        final payload = {
          'imagenes': urls,
          if (tipo != null && tipo.isNotEmpty) 'tipo': tipo,
          if (angulos != null && angulos.isNotEmpty) 'angulos': angulos,
          if (fechasCaptura != null && fechasCaptura.isNotEmpty)
            'fechasCaptura': fechasCaptura,
        };
        final res = await client.post(
          '/servicios/$servicioId/imagenes',
          body: payload,
        );
        if (res is Map<String, dynamic>) {
          resultado = res;
        }
      } catch (backendError) {
        debugPrint(
          'Aviso: Imágenes subidas a Cloudinary exitosamente, '
          'pero hubo una advertencia al registrarlas en backend: $backendError',
        );
      }
    }

    return resultado;
  }
}
