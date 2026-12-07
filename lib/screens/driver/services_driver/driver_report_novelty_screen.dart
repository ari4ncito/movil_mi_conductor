import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/novedad.dart';
import '../../../services/auth_service.dart';
import '../../../services/cloudinary_service.dart';
import '../../../services/geocoding_service.dart';
import '../../../services/http_client.dart';
import '../../../services/novedad_service.dart';
import '../../../services/solicitud_service.dart';
import '../../../theme/mc_theme.dart';
import '../../../widgets/address_verification_field.dart';
import '../../../widgets/mc_ui.dart';
import '../../../widgets/xfile_image_widget.dart';

class DriverReportNoveltyScreen extends StatefulWidget {
  final String? solicitudId;
  final String? conductorId;
  final String? usuarioId;
  final NovedadService? novedadService;

  const DriverReportNoveltyScreen({
    super.key,
    this.solicitudId,
    this.conductorId,
    this.usuarioId,
    this.novedadService,
  });

  @override
  State<DriverReportNoveltyScreen> createState() =>
      _DriverReportNoveltyScreenState();
}

class _DriverReportNoveltyScreenState extends State<DriverReportNoveltyScreen> {
  String? _selectedNovelty;
  final TextEditingController _detailsController = TextEditingController();
  XFile? _photoFile;
  final ImagePicker _picker = ImagePicker();
  bool _isCreating = false;
  bool _cambiarRuta = false;
  bool _submittedOnce = false;
  final TextEditingController _newAddressController = TextEditingController();
  GeocodingResult? _newAddressGeocoding;
  final SolicitudService _solicitudService = SolicitudService();
  late final NovedadService _novedadService =
      widget.novedadService ?? NovedadService();

  final List<String> _novelties = [
    'Choque / Accidente',
    'Incidente de salud',
    'Tráfico pesado',
    'Problemas mecánicos',
  ];

  static const Map<String, IconData> _noveltyIcons = {
    'Choque / Accidente': Icons.car_crash_rounded,
    'Incidente de salud': Icons.medical_services_rounded,
    'Tráfico pesado': Icons.traffic_rounded,
    'Problemas mecánicos': Icons.build_circle_rounded,
  };

  static const Map<String, Map<String, String>> _noveltyConfig = {
    'Choque / Accidente': {
      'tipo': 'VIAL',
      'severidad': 'CRITICA',
      'titulo': 'Choque vehicular en la ruta',
      'defaultDesc':
          'Se presentó una colisión o choque vehicular durante el trayecto.',
    },
    'Incidente de salud': {
      'tipo': 'SALUD',
      'severidad': 'CRITICA',
      'titulo': 'Incidente de salud o emergencia',
      'defaultDesc':
          'Se presentó una eventualidad o emergencia médica que requiere atención.',
    },
    'Tráfico pesado': {
      'tipo': 'VIAL',
      'severidad': 'MEDIA',
      'titulo': 'Tráfico pesado o congestión',
      'defaultDesc':
          'Tráfico pesado y congestión vial que genera demoras en el servicio.',
    },
    'Problemas mecánicos': {
      'tipo': 'MECANICA',
      'severidad': 'ALTA',
      'titulo': 'Falla o problema mecánico',
      'defaultDesc':
          'El vehículo presenta fallas o averías mecánicas imprevistas.',
    },
    'Cambio de ruta': {
      'tipo': 'VIAL',
      'severidad': 'MEDIA',
      'titulo': 'Aviso de cambio de ruta o desvío',
      'defaultDesc':
          'El conductor toma un desvío o ruta alternativa por imprevistos en la vía.',
    },
  };

  @override
  void dispose() {
    _detailsController.dispose();
    _newAddressController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85,
      );
      if (photo != null) {
        setState(() {
          _photoFile = photo;
        });
      }
    } catch (e) {
      debugPrint('No se pudo acceder a la cámara directa: $e');
      try {
        final XFile? galleryPhoto = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
        );
        if (galleryPhoto != null) {
          setState(() {
            _photoFile = galleryPhoto;
          });
        }
      } catch (_) {}
    }
  }

  Future<void> _createNovedad() async {
    setState(() => _submittedOnce = true);

    if (_selectedNovelty == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un tipo de novedad antes de enviar.'),
          backgroundColor: McColors.danger,
        ),
      );
      return;
    }

    final rawUsuarioId = widget.usuarioId?.trim() ??
        (await AuthService.obtenerUsuarioId())?.trim();
    if (!mounted) return;

    bool isValidObjectId(String? id) =>
        id != null && RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id.trim());

    if (rawUsuarioId == null || !isValidObjectId(rawUsuarioId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se puede crear la novedad: falta el ID del usuario válido.',
          ),
        ),
      );
      return;
    }

    final usuarioId = rawUsuarioId.trim();
    final solId = isValidObjectId(widget.solicitudId)
        ? widget.solicitudId!.trim()
        : null;
    final condId = isValidObjectId(widget.conductorId)
        ? widget.conductorId!.trim()
        : null;

    final config = _noveltyConfig[_selectedNovelty] ??
        {
          'tipo': 'OTROS',
          'severidad': 'BAJA',
          'titulo': 'Novedad general en el servicio',
          'defaultDesc':
              'Reporte de novedad imprevista por parte del conductor.',
        };

    final userText = _detailsController.text.trim();
    String finalDesc;
    if (userText.isEmpty) {
      finalDesc = config['defaultDesc']!;
    } else if (userText.length < 10) {
      finalDesc = '${config['defaultDesc']!} - Detalle: $userText';
    } else {
      finalDesc = userText;
    }

    if (finalDesc.length > 1000) {
      finalDesc = finalDesc.substring(0, 1000);
    }

    String titulo = config['titulo']!;
    String? nuevaDireccion;
    if (_cambiarRuta) {
      nuevaDireccion = _newAddressController.text.trim();
      final syntaxErr =
          GeocodingService.instance.validateSyntax(nuevaDireccion);
      if (syntaxErr != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(syntaxErr),
            backgroundColor: McColors.danger,
          ),
        );
        return;
      }
      if (_newAddressGeocoding?.state == GeocodingState.notFound) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'La nueva dirección no fue localizada en la malla vial oficial. Por favor verifícala.',
            ),
            backgroundColor: McColors.danger,
          ),
        );
        return;
      }
      titulo = '$titulo (Cambio a: $nuevaDireccion)';
      finalDesc = '$finalDesc\n[NUEVA DIRECCIÓN / DESTINO]: $nuevaDireccion';
    }
    final tipo = config['tipo']!;
    final severidad = config['severidad']!;

    setState(() => _isCreating = true);
    if (_cambiarRuta && solId != null && nuevaDireccion != null) {
      try {
        await _solicitudService.actualizarDestino(
          solId,
          nuevaDireccion,
          motivo: userText,
          tipoNovedad: tipo,
        );
      } catch (updateErr) {
        debugPrint('Aviso al actualizar destino en solicitud: $updateErr');
      }
    }
    try {
      String? fotoEvidenciaUrl;
      if (_photoFile != null) {
        try {
          fotoEvidenciaUrl = await CloudinaryService.subirImagen(
            _photoFile!,
            folder: 'novedades',
          );
        } catch (uploadErr) {
          debugPrint(
              'Aviso al subir imagen de novedad a Cloudinary: $uploadErr');
        }
      }

      await _novedadService.crearNovedad(
        Novedad(
          titulo: titulo,
          descripcion: finalDesc,
          tipo: tipo,
          severidad: severidad,
          solicitudId: solId,
          conductorId: condId,
          usuarioRegistroId: usuarioId,
          evidenciaUrl: fotoEvidenciaUrl,
          cambiarRuta: _cambiarRuta,
          nuevoDestino: nuevaDireccion,
          motivoDetalle: userText,
          rutaNueva: _cambiarRuta && nuevaDireccion != null
              ? {'destino': nuevaDireccion}
              : null,
          estadoNovedad: 'PENDIENTE',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Novedad reportada exitosamente.')),
      );
      Navigator.pop(context, {
        'cambioRuta': _cambiarRuta,
        'nuevaDireccion': nuevaDireccion,
        'motivo': _selectedNovelty,
      });
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo reportar la novedad: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showNoveltyError = _submittedOnce && _selectedNovelty == null;
    final routeHasError = _cambiarRuta &&
        _submittedOnce &&
        (GeocodingService.instance.validateSyntax(_newAddressController.text) !=
                null ||
            _newAddressGeocoding?.state == GeocodingState.notFound);

    return Scaffold(
      backgroundColor: McColors.background,
      appBar: buildMcFormAppBar(
        context,
        title: 'Reportar Novedad',
        subtitle: 'Informa incidentes o desvíos del recorrido',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de selección de tipo de novedad
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: showNoveltyError ? const Color(0xFFFFF5F6) : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: showNoveltyError ? McColors.danger : McColors.border,
                    width: showNoveltyError ? 1.5 : 1,
                  ),
                  boxShadow: McColors.softCardShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const McFormSectionHeader(
                      stepBadge: 'Paso 01',
                      title: 'Tipo de Novedad',
                      subtitle:
                          'Selecciona el evento ocurrido durante el servicio.',
                      icon: Icons.warning_amber_rounded,
                    ),
                    if (showNoveltyError) ...[
                      const SizedBox(height: 10),
                      const Row(
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 15, color: McColors.danger),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Debes seleccionar el tipo de novedad.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: McColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    ..._novelties.map((novelty) {
                      final isSelected = _selectedNovelty == novelty;
                      final sev = _noveltyConfig[novelty]?['severidad'] ?? '';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: McPressable(
                          onTap: () {
                            setState(() {
                              _selectedNovelty = novelty;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              gradient:
                                  isSelected ? McColors.heroGradient : null,
                              color: isSelected ? null : McColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? McColors.accent
                                    : McColors.border,
                                width: isSelected ? 1.6 : 1,
                              ),
                              boxShadow: isSelected
                                  ? McColors.softCardShadow(opacity: 0.14)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? McColors.accent
                                        : McColors.petrolPale,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    _noveltyIcons[novelty] ??
                                        Icons.report_problem_rounded,
                                    color: isSelected
                                        ? McColors.bgDeep
                                        : McColors.petrolBase,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        novelty,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: isSelected
                                              ? Colors.white
                                              : McColors.textPrimary,
                                        ),
                                      ),
                                      if (sev.isNotEmpty)
                                        Text(
                                          'Prioridad $sev',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? McColors.accent
                                                : McColors.textSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? McColors.accent
                                        : Colors.white,
                                    border: Border.all(
                                      color: isSelected
                                          ? McColors.accent
                                          : McColors.border,
                                      width: 2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: McColors.bgDeep,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tarjeta interactiva de cambio de ruta
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: routeHasError
                      ? const Color(0xFFFFF5F6)
                      : (_cambiarRuta ? const Color(0xFFECFDF5) : Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: routeHasError
                        ? McColors.danger
                        : (_cambiarRuta ? McColors.success : McColors.border),
                    width: (routeHasError || _cambiarRuta) ? 1.5 : 1,
                  ),
                  boxShadow: McColors.softCardShadow(opacity: 0.05),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _cambiarRuta
                                ? McColors.success
                                : McColors.petrolPale,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.alt_route_rounded,
                            color: _cambiarRuta
                                ? Colors.white
                                : McColors.petrolBase,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '¿Requiere cambio de ruta?',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: McColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _cambiarRuta
                                    ? 'Se avisará al cliente y se trazará una ruta alterna.'
                                    : 'Activa si este incidente obliga a tomar un desvío.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _cambiarRuta
                                      ? McColors.successDark
                                      : McColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _cambiarRuta,
                          activeThumbColor: McColors.success,
                          onChanged: (val) {
                            setState(() => _cambiarRuta = val);
                          },
                        ),
                      ],
                    ),
                    if (_cambiarRuta) ...[
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: McColors.border),
                      const SizedBox(height: 14),
                      AddressVerificationField(
                        controller: _newAddressController,
                        label: 'Nueva Dirección de Destino',
                        hint: 'Ej: Carrera 43A # 1-50, Medellín',
                        icon: Icons.location_on_rounded,
                        iconColor: McColors.successDark,
                        forceValidate: _submittedOnce,
                        onResultChanged: (res) {
                          setState(() => _newAddressGeocoding = res);
                        },
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Detalles adicionales
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: McColors.border),
                  boxShadow: McColors.softCardShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const McFormSectionHeader(
                      stepBadge: 'Paso 02',
                      title: 'Detalles Adicionales',
                      subtitle: 'Agrega contexto útil para soporte y el cliente.',
                      icon: Icons.notes_rounded,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _detailsController,
                      maxLines: 4,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: McColors.textPrimary,
                        height: 1.4,
                      ),
                      decoration: mcFormInputDecoration(
                        hintText: 'Describe brevemente lo sucedido...',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Evidencia fotográfica
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: McColors.border),
                  boxShadow: McColors.softCardShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const McFormSectionHeader(
                      stepBadge: 'Paso 03',
                      title: 'Evidencia Fotográfica',
                      subtitle: 'Opcional · Ayuda a documentar el reporte.',
                      icon: Icons.photo_camera_rounded,
                    ),
                    const SizedBox(height: 14),
                    if (_photoFile != null)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: XFileImageWidget(
                              file: _photoFile!,
                              width: double.infinity,
                              height: 185,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: McPressable(
                              onTap: () {
                                setState(() {
                                  _photoFile = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: McColors.danger,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: McPressable(
                              onTap: _takePhoto,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: McColors.bgDeep.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color:
                                        McColors.accent.withValues(alpha: 0.6),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.camera_alt_rounded,
                                      color: McColors.accent,
                                      size: 15,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Cambiar foto',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      McPressable(
                        onTap: _takePhoto,
                        child: Container(
                          width: double.infinity,
                          height: 138,
                          decoration: BoxDecoration(
                            color: McColors.petrolTint,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: McColors.accent.withValues(alpha: 0.7),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: const BoxDecoration(
                                  gradient: McColors.heroGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: McColors.accent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Tomar Foto con la Cámara',
                                style: TextStyle(
                                  color: McColors.bgDeep,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Toca para abrir la cámara del dispositivo',
                                style: TextStyle(
                                  color: McColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              McPillButton(
                label: 'Reportar Novedad',
                icon: Icons.send_rounded,
                isLoading: _isCreating,
                onTap: !_isCreating ? _createNovedad : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
