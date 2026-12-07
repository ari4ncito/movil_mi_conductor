import 'package:flutter/material.dart';

import '../services/http_client.dart';
import '../services/servicio_service.dart';
import '../theme/mc_theme.dart';

/// Sección reutilizable con los dos botones de evidencias del vehículo
/// (inicio y finalización del servicio) para la vista de llegada y el historial.
class VehicleEvidenceButtonsSection extends StatefulWidget {
  final String? solicitudId;
  final String? estadoSolicitud;
  final ServicioService? servicioService;
  final bool compact;

  const VehicleEvidenceButtonsSection({
    super.key,
    required this.solicitudId,
    this.estadoSolicitud,
    this.servicioService,
    this.compact = false,
  });

  @override
  State<VehicleEvidenceButtonsSection> createState() =>
      _VehicleEvidenceButtonsSectionState();
}

class _VehicleEvidenceButtonsSectionState
    extends State<VehicleEvidenceButtonsSection> {
  late final ServicioService _servicioService =
      widget.servicioService ?? ServicioService();

  EvidenciasServicio? _evidencias;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarEvidencias();
  }

  @override
  void didUpdateWidget(covariant VehicleEvidenceButtonsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.solicitudId != widget.solicitudId ||
        oldWidget.estadoSolicitud != widget.estadoSolicitud) {
      _cargarEvidencias();
    }
  }

  Future<void> _cargarEvidencias() async {
    final solId = widget.solicitudId?.trim() ?? '';
    if (solId.isEmpty) {
      if (mounted) {
        setState(() {
          _evidencias = EvidenciasServicio(
            estadoSolicitud: widget.estadoSolicitud,
          );
          _loading = false;
          _error = null;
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
      final result = await _servicioService.obtenerEvidenciasPorSolicitud(
        solId,
        estadoSolicitudFallback: widget.estadoSolicitud,
      );
      if (mounted) {
        setState(() {
          _evidencias = result;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'No se pudieron consultar las fotografías del vehículo.';
          _loading = false;
        });
      }
    }
  }

  bool get _servicioFinalizado {
    if (_evidencias != null && _evidencias!.estaFinalizado) return true;
    final est = (widget.estadoSolicitud ?? '').toUpperCase();
    return est.contains('COMPLET') || est.contains('FINALIZ');
  }

  bool get _entregaDisponible {
    if (_evidencias == null) return _servicioFinalizado;
    return _evidencias!.fotosEntrega.isNotEmpty || _servicioFinalizado;
  }

  void _abrirGaleria({required bool esEntrega}) {
    final fotos = esEntrega
        ? (_evidencias?.fotosEntrega ?? const <FotoEvidenciaVehiculo>[])
        : (_evidencias?.fotosInicio ?? const <FotoEvidenciaVehiculo>[]);

    showVehicleEvidenceGallerySheet(
      context,
      titulo: esEntrega
          ? 'Fotos al finalizar el servicio'
          : 'Fotos al inicio del servicio',
      subtitulo: esEntrega
          ? 'Verificación de entrega registrada por el conductor'
          : 'Inspección inicial registrada al recibir el vehículo',
      fotos: fotos,
      solicitudId: widget.solicitudId,
      esEntrega: esEntrega,
      servicioService: _servicioService,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fotosInicioCount = _evidencias?.fotosInicio.length ?? 0;
    final fotosEntregaCount = _evidencias?.fotosEntrega.length ?? 0;
    final entregaHabilitada = !_loading && _entregaDisponible;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.compact ? 14 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(widget.compact ? 16 : 22),
        border: Border.all(color: McColors.border),
        boxShadow: widget.compact
            ? null
            : [
                BoxShadow(
                  color: McColors.bgDeep.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: McColors.petrolBase.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.photo_library_outlined,
                  color: McColors.petrolBase,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Evidencias fotográficas del vehículo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: McColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Revisa el estado de tu vehículo al inicio y al final del servicio.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: McColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: McColors.accent,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Cargando evidencias del vehículo...',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: McColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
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
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: McColors.danger.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: McColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: McColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _cargarEvidencias,
                    style: TextButton.styleFrom(
                      foregroundColor: McColors.petrolBase,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Reintentar',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            // Botón 1: Ver fotos al inicio del servicio (principal naranja)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _abrirGaleria(esEntrega: false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: McColors.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.camera_alt_rounded, size: 19),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Ver fotos al inicio del servicio',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$fotosInicioCount',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Botón 2: Ver fotos al finalizar el servicio (secundario con borde o deshabilitado)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: entregaHabilitada
                    ? () => _abrirGaleria(esEntrega: true)
                    : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: McColors.petrolDark,
                  disabledForegroundColor: McColors.textSecondary,
                  backgroundColor: entregaHabilitada
                      ? Colors.white
                      : const Color(0xFFF3F5F7),
                  side: BorderSide(
                    color: entregaHabilitada
                        ? McColors.petrolBase
                        : McColors.border,
                    width: entregaHabilitada ? 1.4 : 1,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      entregaHabilitada
                          ? Icons.verified_outlined
                          : Icons.lock_clock_outlined,
                      size: 19,
                      color: entregaHabilitada
                          ? McColors.petrolBase
                          : McColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ver fotos al finalizar el servicio',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: entregaHabilitada
                                  ? McColors.petrolDark
                                  : McColors.textSecondary,
                            ),
                          ),
                          if (!entregaHabilitada) ...[
                            const SizedBox(height: 2),
                            const Text(
                              'Disponible cuando el conductor entregue el vehículo',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: McColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (entregaHabilitada)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: McColors.petrolBase.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$fotosEntregaCount',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: McColors.petrolBase,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Abre la hoja inferior con la galería de evidencias del vehículo (cuadrícula 2x2).
Future<void> showVehicleEvidenceGallerySheet(
  BuildContext context, {
  required String titulo,
  required String subtitulo,
  required List<FotoEvidenciaVehiculo> fotos,
  String? solicitudId,
  bool esEntrega = false,
  ServicioService? servicioService,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => VehicleEvidenceGallerySheet(
      titulo: titulo,
      subtitulo: subtitulo,
      fotosIniciales: fotos,
      solicitudId: solicitudId,
      esEntrega: esEntrega,
      servicioService: servicioService,
    ),
  );
}

class VehicleEvidenceGallerySheet extends StatefulWidget {
  final String titulo;
  final String subtitulo;
  final List<FotoEvidenciaVehiculo> fotosIniciales;
  final String? solicitudId;
  final bool esEntrega;
  final ServicioService? servicioService;

  const VehicleEvidenceGallerySheet({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.fotosIniciales,
    this.solicitudId,
    this.esEntrega = false,
    this.servicioService,
  });

  @override
  State<VehicleEvidenceGallerySheet> createState() =>
      _VehicleEvidenceGallerySheetState();
}

class _VehicleEvidenceGallerySheetState
    extends State<VehicleEvidenceGallerySheet> {
  late List<FotoEvidenciaVehiculo> _fotos = widget.fotosIniciales;
  bool _loading = false;
  String? _error;

  Future<void> _recargar() async {
    final solId = widget.solicitudId?.trim() ?? '';
    if (solId.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = widget.servicioService ?? ServicioService();
      final res = await service.obtenerEvidenciasPorSolicitud(solId);
      if (mounted) {
        setState(() {
          _fotos = widget.esEntrega ? res.fotosEntrega : res.fotosInicio;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'No se pudieron actualizar las fotos del servicio.';
          _loading = false;
        });
      }
    }
  }

  void _abrirVisorCompleto(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FullScreenEvidenceViewer(
          titulo: widget.titulo,
          fotos: _fotos,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      color: widget.esEntrega
                          ? McColors.petrolBase.withValues(alpha: 0.12)
                          : McColors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      widget.esEntrega
                          ? Icons.verified_outlined
                          : Icons.camera_alt_rounded,
                      color: widget.esEntrega
                          ? McColors.petrolBase
                          : McColors.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.titulo,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: McColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitulo,
                          style: const TextStyle(
                            fontSize: 12,
                            color: McColors.textSecondary,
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

            // Contenido
            Flexible(
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(color: McColors.accent),
                      ),
                    )
                  : _error != null
                      ? _buildErrorState()
                      : _fotos.isEmpty
                          ? _buildEmptyState()
                          : SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: McColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: McColors.border),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.touch_app_rounded,
                                          size: 16,
                                          color: McColors.petrolBase,
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Toca cualquier fotografía para verla en pantalla completa con zoom.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: McColors.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _fotos.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.84,
                                    ),
                                    itemBuilder: (context, index) {
                                      final foto = _fotos[index];
                                      return _buildPhotoCard(foto, index);
                                    },
                                  ),
                                ],
                              ),
                            ),
            ),

            // Botón cerrar inferior
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: McColors.petrolDark,
                    side: const BorderSide(color: McColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Cerrar',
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

  Widget _buildPhotoCard(FotoEvidenciaVehiculo foto, int index) {
    final fechaTexto = _formatFechaHora(foto.fechaHora);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _abrirVisorCompleto(index),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: McColors.border),
            boxShadow: [
              BoxShadow(
                color: McColors.bgDeep.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      foto.url,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: McColors.background,
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: McColors.accent,
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: McColors.background,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              color: McColors.textSecondary,
                              size: 28,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Sin vista previa',
                              style: TextStyle(
                                fontSize: 11,
                                color: McColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: McColors.bgDeep.withValues(alpha: 0.72),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      foto.etiqueta,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: McColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: McColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            fechaTexto,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: McColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 38),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: McColors.petrolBase.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.no_photography_outlined,
              color: McColors.petrolBase,
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aún no hay fotografías disponibles',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: McColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.esEntrega
                ? 'Cuando el conductor registre la verificación de entrega del vehículo, las fotos aparecerán aquí.'
                : 'El conductor todavía no ha registrado fotografías de inspección inicial para este servicio.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: McColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (widget.solicitudId != null && widget.solicitudId!.isNotEmpty) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _recargar,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Actualizar'),
              style: TextButton.styleFrom(foregroundColor: McColors.petrolBase),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: McColors.danger,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Ocurrió un error al cargar las fotografías.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              color: McColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _recargar,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: McColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FullScreenEvidenceViewer extends StatefulWidget {
  final String titulo;
  final List<FotoEvidenciaVehiculo> fotos;
  final int initialIndex;

  const _FullScreenEvidenceViewer({
    required this.titulo,
    required this.fotos,
    required this.initialIndex,
  });

  @override
  State<_FullScreenEvidenceViewer> createState() =>
      _FullScreenEvidenceViewerState();
}

class _FullScreenEvidenceViewerState extends State<_FullScreenEvidenceViewer> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex;
  final TransformationController _transformController =
      TransformationController();
  double _zoomLevel = 1.0;

  @override
  void dispose() {
    _pageController.dispose();
    _transformController.dispose();
    super.dispose();
  }

  void _setZoom(double nextZoom) {
    final clamped = nextZoom.clamp(1.0, 4.0);
    setState(() {
      _zoomLevel = clamped;
      _transformController.value = Matrix4.diagonal3Values(clamped, clamped, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fotoActual = widget.fotos[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF071922),
      appBar: AppBar(
        backgroundColor: const Color(0xFF071922),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fotoActual.etiqueta,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              '${_currentIndex + 1} de ${widget.fotos.length} · ${_formatFechaHora(fotoActual.fechaHora)}',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Alejar',
            icon: const Icon(Icons.zoom_out_rounded),
            onPressed: _zoomLevel > 1.0 ? () => _setZoom(_zoomLevel - 0.5) : null,
          ),
          IconButton(
            tooltip: 'Acercar',
            icon: const Icon(Icons.zoom_in_rounded),
            onPressed: _zoomLevel < 4.0 ? () => _setZoom(_zoomLevel + 0.5) : null,
          ),
          if (_zoomLevel > 1.01)
            IconButton(
              tooltip: 'Restablecer zoom',
              icon: const Icon(Icons.fit_screen_rounded),
              onPressed: () => _setZoom(1.0),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.fotos.length,
              physics: _zoomLevel > 1.05
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              onPageChanged: (idx) {
                setState(() {
                  _currentIndex = idx;
                  _zoomLevel = 1.0;
                  _transformController.value = Matrix4.identity();
                });
              },
              itemBuilder: (context, index) {
                final foto = widget.fotos[index];
                return Center(
                  child: InteractiveViewer(
                    transformationController:
                        index == _currentIndex ? _transformController : null,
                    minScale: 1.0,
                    maxScale: 4.0,
                    onInteractionEnd: (_) {
                      if (index == _currentIndex) {
                        final scale =
                            _transformController.value.getMaxScaleOnAxis();
                        setState(() => _zoomLevel = scale);
                      }
                    },
                    child: Image.network(
                      foto.url,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: McColors.accent,
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white54,
                              size: 48,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No se pudo cargar esta fotografía.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Barra inferior de miniaturas / navegación
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              color: Colors.black.withValues(alpha: 0.45),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.pinch_rounded,
                        color: McColors.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Pellizca para hacer zoom · Desliza para cambiar de foto',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                  if (widget.fotos.length > 1) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 52,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: widget.fotos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final active = idx == _currentIndex;
                          return GestureDetector(
                            onTap: () {
                              _pageController.animateToPage(
                                idx,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOut,
                              );
                            },
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active
                                      ? McColors.accent
                                      : Colors.white24,
                                  width: active ? 2.2 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                widget.fotos[idx].url,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.white54,
                                  size: 18,
                                ),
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
        ],
      ),
    );
  }
}

String _formatFechaHora(DateTime? date) {
  if (date == null) return 'Fecha no registrada';
  final local = date.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final y = local.year;
  final h = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return '$d/$m/$y · $h:$min';
}
