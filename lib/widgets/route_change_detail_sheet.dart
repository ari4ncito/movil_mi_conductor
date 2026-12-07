import 'package:flutter/material.dart';

import '../models/notificacion.dart';
import '../models/novedad.dart';
import '../models/solicitud.dart';
import '../services/http_client.dart';
import '../services/novedad_service.dart';
import '../theme/mc_theme.dart';

/// Modelo unificado para mostrar el detalle de un cambio de ruta al cliente.
class CambioRutaDetalle {
  final String tipoNovedad;
  final String motivo;
  final String direccionAnterior;
  final String nuevaDireccion;
  final DateTime? fechaHora;
  final List<String> fotosEvidencia;
  final String? novedadId;
  final String? solicitudId;

  const CambioRutaDetalle({
    required this.tipoNovedad,
    required this.motivo,
    required this.direccionAnterior,
    required this.nuevaDireccion,
    this.fechaHora,
    this.fotosEvidencia = const [],
    this.novedadId,
    this.solicitudId,
  });

  static const String motivoVacioTexto = 'El conductor no registró un motivo';

  String get motivoVisible =>
      motivo.trim().isNotEmpty ? motivo.trim() : motivoVacioTexto;

  String get etiquetaTipo => formatearTipoNovedad(tipoNovedad);

  static String formatearTipoNovedad(String? tipo) {
    final norm = (tipo ?? '').trim().toUpperCase();
    switch (norm) {
      case 'CAMBIO_RUTA':
        return 'Cambio de ruta';
      case 'VIAL':
      case 'ACCIDENTE':
        return 'Incidente vial';
      case 'TRAFICO_PESADO':
        return 'Tráfico pesado';
      case 'DESVIO_OBRAS':
        return 'Desvío por obras';
      case 'BLOQUEO_VIA':
      case 'BLOQUEO_TOTAL_VIA':
        return 'Bloqueo vial';
      case 'MECANICA':
      case 'FALLA_MECANICA':
      case 'FALLA_MECANICA_GRAVE':
      case 'FALLA_MECANICA_LEVE':
        return 'Problema mecánico';
      case 'SALUD':
      case 'EMERGENCIA_MEDICA':
        return 'Incidente de salud';
      case 'CLIMA_ADVERSO':
        return 'Clima adverso';
      case 'CONTROLES_RETENES':
      case 'RETEN_AUTORIDAD':
        return 'Control de autoridad';
      case 'CLIENTE':
        return 'Novedad con el cliente';
      default:
        if (norm.isEmpty) return 'Cambio de ruta';
        final clean = norm.toLowerCase().replaceAll('_', ' ');
        return clean[0].toUpperCase() + clean.substring(1);
    }
  }

  static String limpiarDescripcionMotivo(String? raw) {
    if (raw == null) return '';
    final cleaned = raw
        .replaceAll(RegExp(r'\n?\[NUEVA DIRECCI[ÓO]N\s*\/\s*DESTINO\]:.*$', caseSensitive: false, dotAll: true), '')
        .trim();
    return cleaned;
  }

  static String? extraerNuevoDestinoDeDescripcion(String? raw) {
    if (raw == null) return null;
    final match = RegExp(
      r'\[NUEVA DIRECCI[ÓO]N\s*\/\s*DESTINO\]:\s*(.+)',
      caseSensitive: false,
    ).firstMatch(raw);
    return match?.group(1)?.trim();
  }

  static bool esNovedadDeCambioRuta(Novedad nov) {
    final tipo = (nov.tipo ?? '').toUpperCase();
    final desc = nov.descripcion ?? '';
    final titulo = (nov.titulo ?? '').toLowerCase();
    final rutaNuevaDest = nov.rutaNueva?['destino']?.toString().trim() ?? '';
    return tipo == 'CAMBIO_RUTA' ||
        nov.cambiarRuta == true ||
        rutaNuevaDest.isNotEmpty ||
        (nov.nuevoDestino != null && nov.nuevoDestino!.trim().isNotEmpty) ||
        desc.contains('[NUEVA DIRECCIÓN / DESTINO]') ||
        titulo.contains('cambio de ruta') ||
        titulo.contains('cambio a:') ||
        titulo.contains('desvío');
  }

  static bool esNotificacionDeCambioRuta(Notificacion notif) {
    if (notif.datosExtra['cambioRuta'] == true) return true;
    final tipo = notif.tipo.toUpperCase();
    if (tipo == 'CAMBIO_RUTA') return true;
    final titulo = notif.titulo.toLowerCase();
    final mensaje = notif.mensaje.toLowerCase();
    return titulo.contains('cambio de ruta') ||
        titulo.contains('ruta de tu servicio cambió') ||
        titulo.contains('ruta cambio') ||
        titulo.contains('desvío') ||
        mensaje.contains('nueva dirección') ||
        mensaje.contains('cambio de ruta') ||
        mensaje.contains('nuevo destino');
  }

  static CambioRutaDetalle desdeNovedad(
    Novedad nov, {
    Solicitud? solicitud,
  }) {
    final nuevaDir = nov.rutaNueva?['destino']?.toString().trim() ??
        nov.nuevoDestino?.trim() ??
        extraerNuevoDestinoDeDescripcion(nov.descripcion) ??
        solicitud?.cambioRuta?['nuevoDestino']?.toString().trim() ??
        solicitud?.destino ??
        'No especificada';

    final dirAnterior = nov.rutaInicial?['destino']?.toString().trim() ??
        solicitud?.cambioRuta?['direccionAnterior']?.toString().trim() ??
        solicitud?.destinoInicial?.trim() ??
        'Destino inicial programado';

    final motivoDirecto = (nov.motivoDetalle ?? '').trim();
    final motivoDesc = limpiarDescripcionMotivo(nov.descripcion);
    final motivoSol = (solicitud?.cambioRuta?['motivo'] ?? '').toString().trim();

    String motivoFinal = '';
    if (motivoDirecto.isNotEmpty) {
      motivoFinal = motivoDirecto;
    } else if (motivoDesc.isNotEmpty) {
      motivoFinal = motivoDesc;
    } else if (motivoSol.isNotEmpty) {
      motivoFinal = motivoSol;
    }

    final fotos = <String>[];
    if (nov.fotosEvidencia != null) {
      for (final f in nov.fotosEvidencia!) {
        final s = f.trim();
        if (s.isNotEmpty && !fotos.contains(s)) fotos.add(s);
      }
    }
    if (nov.evidenciaUrl != null && nov.evidenciaUrl!.trim().isNotEmpty) {
      final s = nov.evidenciaUrl!.trim();
      if (!fotos.contains(s)) fotos.insert(0, s);
    }

    return CambioRutaDetalle(
      tipoNovedad: nov.tipo ?? 'CAMBIO_RUTA',
      motivo: motivoFinal,
      direccionAnterior: dirAnterior,
      nuevaDireccion: nuevaDir,
      fechaHora: nov.createdAt ?? nov.updatedAt,
      fotosEvidencia: fotos,
      novedadId: nov.id,
      solicitudId: nov.solicitudId ?? solicitud?.id,
    );
  }

  static CambioRutaDetalle? desdeSolicitud(Solicitud? solicitud) {
    if (solicitud == null) return null;
    final cr = solicitud.cambioRuta;
    final destIni = solicitud.destinoInicial?.trim() ??
        cr?['direccionAnterior']?.toString().trim() ??
        '';
    final destFinal = cr?['nuevoDestino']?.toString().trim() ??
        solicitud.destino?.trim() ??
        '';

    final hayCambio = (cr != null &&
            ((cr['nuevoDestino']?.toString().trim().isNotEmpty ?? false) ||
                (cr['fechaCambio'] != null))) ||
        (destIni.isNotEmpty &&
            destFinal.isNotEmpty &&
            destIni.toLowerCase() != destFinal.toLowerCase());

    if (!hayCambio) return null;

    final fotosRaw = cr?['fotosEvidencia'];
    final fotos = fotosRaw is List
        ? fotosRaw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    final fechaRaw = cr?['fechaCambio'];
    final fecha = fechaRaw != null ? DateTime.tryParse(fechaRaw.toString()) : solicitud.updatedAt;

    return CambioRutaDetalle(
      tipoNovedad: cr?['tipoNovedad']?.toString() ?? 'CAMBIO_RUTA',
      motivo: (cr?['motivo'] ?? '').toString().trim(),
      direccionAnterior: destIni.isNotEmpty ? destIni : 'Destino inicial programado',
      nuevaDireccion: destFinal.isNotEmpty ? destFinal : (solicitud.destino ?? 'No especificada'),
      fechaHora: fecha,
      fotosEvidencia: fotos,
      novedadId: cr?['novedadId']?.toString(),
      solicitudId: solicitud.id,
    );
  }

  static CambioRutaDetalle desdeNotificacion(Notificacion notif) {
    final extra = notif.datosExtra;
    final fotosRaw = extra['fotosEvidencia'];
    final fotos = fotosRaw is List
        ? fotosRaw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    final fechaRaw = extra['fechaCambio'];
    final fecha = fechaRaw != null
        ? DateTime.tryParse(fechaRaw.toString())
        : (notif.createdAt ?? notif.updatedAt);

    final motivoExtra = (extra['motivo'] ?? '').toString().trim();

    return CambioRutaDetalle(
      tipoNovedad: (extra['tipoNovedad'] ?? extra['tipo'] ?? 'CAMBIO_RUTA').toString(),
      motivo: motivoExtra,
      direccionAnterior: (extra['direccionAnterior'] ?? 'Destino inicial programado').toString(),
      nuevaDireccion: (extra['nuevaDireccion'] ?? 'Nuevo destino actualizado').toString(),
      fechaHora: fecha,
      fotosEvidencia: fotos,
      novedadId: notif.novedadId,
      solicitudId: notif.solicitudId,
    );
  }
}

/// Construye la lista consolidada de cambios de ruta combinando novedades y la solicitud.
List<CambioRutaDetalle> extraerCambiosRuta({
  Solicitud? solicitud,
  List<Novedad> novedades = const [],
}) {
  final cambios = <CambioRutaDetalle>[];

  for (final nov in novedades) {
    if (CambioRutaDetalle.esNovedadDeCambioRuta(nov)) {
      cambios.add(CambioRutaDetalle.desdeNovedad(nov, solicitud: solicitud));
    }
  }

  if (cambios.isEmpty) {
    final desdeSol = CambioRutaDetalle.desdeSolicitud(solicitud);
    if (desdeSol != null) {
      cambios.add(desdeSol);
    }
  }

  return cambios;
}

/// Muestra la hoja inferior con el detalle completo del cambio de ruta.
Future<void> showRouteChangeDetailSheet(
  BuildContext context, {
  required CambioRutaDetalle detalle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _RouteChangeDetailSheet(detalle: detalle),
  );
}

class _RouteChangeDetailSheet extends StatelessWidget {
  final CambioRutaDetalle detalle;

  const _RouteChangeDetailSheet({required this.detalle});

  void _abrirFotoZoom(BuildContext context, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _EvidencePhotoZoomScreen(url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fechaTexto = _formatFechaHoraRuta(detalle.fechaHora);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Encabezado
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: McColors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.alt_route_rounded,
                      color: McColors.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalle del cambio de ruta',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            color: McColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          fechaTexto,
                          style: const TextStyle(
                            fontSize: 12,
                            color: McColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: McColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            const Divider(height: 1, color: McColors.border),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tipo de novedad
                    Row(
                      children: [
                        const Text(
                          'TIPO DE NOVEDAD',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: McColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: McColors.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: McColors.accent.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            detalle.etiquetaTipo,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Motivo escrito por el conductor
                    const Text(
                      'MOTIVO REGISTRADO POR EL CONDUCTOR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: McColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8ED),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: McColors.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 19,
                            color: McColors.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              detalle.motivoVisible,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.45,
                                fontWeight: detalle.motivo.trim().isNotEmpty
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                fontStyle: detalle.motivo.trim().isNotEmpty
                                    ? FontStyle.normal
                                    : FontStyle.italic,
                                color: McColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Dirección anterior -> Nueva dirección
                    const Text(
                      'ACTUALIZACIÓN DE DIRECCIÓN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: McColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: McColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: McColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 3),
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade400,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'DIRECCIÓN ANTERIOR',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: McColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      detalle.direccionAnterior,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: Colors.grey.shade600,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 5, top: 4, bottom: 4),
                            child: Container(
                              width: 2,
                              height: 18,
                              color: McColors.accent.withValues(alpha: 0.6),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 3),
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: McColors.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'NUEVA DIRECCIÓN',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: McColors.accent,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      detalle.nuevaDireccion,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: McColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Fotos de evidencia (si existen)
                    if (detalle.fotosEvidencia.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'FOTOS DE EVIDENCIA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: McColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 128,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: detalle.fotosEvidencia.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, idx) {
                            final url = detalle.fotosEvidencia[idx];
                            return GestureDetector(
                              onTap: () => _abrirFotoZoom(context, url),
                              child: Container(
                                width: 148,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: McColors.border),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: McColors.background,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                          color: McColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 6,
                                      right: 6,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: McColors.bgDeep.withValues(alpha: 0.72),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.zoom_in_rounded,
                                          color: Colors.white,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: McColors.petrolBase,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Entendido',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvidencePhotoZoomScreen extends StatelessWidget {
  final String url;

  const _EvidencePhotoZoomScreen({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071922),
      appBar: AppBar(
        backgroundColor: const Color(0xFF071922),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Evidencia de cambio de ruta',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'No se pudo cargar la imagen de evidencia.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sección reutilizable "Cambios de ruta" para el detalle del historial y la pantalla de llegada.
class RouteChangesSection extends StatefulWidget {
  final Solicitud solicitud;
  final NovedadService? novedadService;
  final bool hideIfEmpty;

  const RouteChangesSection({
    super.key,
    required this.solicitud,
    this.novedadService,
    this.hideIfEmpty = false,
  });

  @override
  State<RouteChangesSection> createState() => _RouteChangesSectionState();
}

class _RouteChangesSectionState extends State<RouteChangesSection> {
  late final NovedadService _novedadService =
      widget.novedadService ?? NovedadService();

  List<CambioRutaDetalle> _cambios = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarCambios();
  }

  Future<void> _cargarCambios() async {
    final solId = widget.solicitud.id?.trim() ?? '';
    final inicial = extraerCambiosRuta(solicitud: widget.solicitud);

    if (solId.isEmpty) {
      if (mounted) {
        setState(() {
          _cambios = inicial;
          _loading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final novedades = await _novedadService.obtenerNovedadesPorSolicitud(solId);
      final combinados = extraerCambiosRuta(
        solicitud: widget.solicitud,
        novedades: novedades,
      );
      if (mounted) {
        setState(() {
          _cambios = combinados;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _cambios = inicial;
          _error = inicial.isEmpty ? e.message : null;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _cambios = inicial;
          _error = inicial.isEmpty
              ? 'No se pudieron consultar los cambios de ruta.'
              : null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hideIfEmpty && !_loading && _error == null && _cambios.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.alt_route_rounded, size: 16, color: McColors.petrolBase),
            SizedBox(width: 8),
            Text(
              'CAMBIOS DE RUTA',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: McColors.petrolBase,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_loading)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: McColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: McColors.border),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: McColors.accent,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Consultando cambios de ruta...',
                  style: TextStyle(fontSize: 12.5, color: McColors.textSecondary),
                ),
              ],
            ),
          )
        else if (_error != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: McColors.danger.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 18, color: McColors.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(fontSize: 12, color: McColors.danger),
                  ),
                ),
                TextButton(
                  onPressed: _cargarCambios,
                  child: const Text('Reintentar', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          )
        else if (_cambios.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: McColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: McColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 18, color: McColors.success),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No se registraron cambios de ruta en este servicio.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: McColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ..._cambios.map(
            (cambio) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: McColors.accent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            cambio.etiquetaTipo,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF9A3412),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _formatFechaHoraRuta(cambio.fechaHora),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9A3412),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cambio.motivoVisible,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: McColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Nuevo destino: ${cambio.nuevaDireccion}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFC2410C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => showRouteChangeDetailSheet(
                          context,
                          detalle: cambio,
                        ),
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: const Text(
                          'Ver motivo y detalle',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF9A3412),
                          side: const BorderSide(color: McColors.accent),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _formatFechaHoraRuta(DateTime? date) {
  if (date == null) return 'Fecha no registrada';
  final local = date.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final y = local.year;
  final h = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return '$d/$m/$y · $h:$min';
}
