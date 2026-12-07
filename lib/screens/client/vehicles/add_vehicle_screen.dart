import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/auth_service.dart';
import '../../../services/vehiculo_service.dart';
import '../../../services/cloudinary_service.dart';
import '../../../theme/mc_theme.dart';
import '../../../utils/vehicle_validators.dart';
import '../../../widgets/mc_ui.dart';

class AppColors {
  static const Color background = McColors.background;
  static const Color petrolDark = McColors.bgDeep;
  static const Color petrolBase = McColors.petrolBase;
  static const Color petrolLight = McColors.petrolLight;
  static const Color slateGray = McColors.textSecondary;
  static const Color borderGray = McColors.border;
  static const Color textPrimary = McColors.textPrimary;
  static const Color accentOrange = McColors.accent;
  static const Color accentOrangeBg = McColors.accentSoft;
  static const Color white = Colors.white;
  static const Color danger = McColors.danger;
  static const Color success = McColors.success;
}

class AddVehicleScreen extends StatefulWidget {
  final dynamic vehicleToEdit;
  const AddVehicleScreen({super.key, this.vehicleToEdit});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  // ─────────────────────────────────────────────
  // CONTROLADORES: DATOS BÁSICOS
  // ─────────────────────────────────────────────
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _platesController = TextEditingController();
  final _colorController = TextEditingController();
  final _yearController = TextEditingController();
  final _vehicleTypeController = TextEditingController();

  final _tipoFocus = FocusNode();
  final _platesFocus = FocusNode();
  final _brandFocus = FocusNode();
  final _modelFocus = FocusNode();
  final _yearFocus = FocusNode();
  final _colorFocus = FocusNode();

  final Set<String> _touched = {};
  bool _submittedOnce = false;

  static const List<String> _suggestedVehicleTypes = [
    'Automóvil',
    'Sedán',
    'SUV',
    'Camioneta',
    'Hatchback',
    'Pickup',
    'Van',
    'Motocicleta',
    'Campero',
    'Coupé',
    'Furgón',
  ];

  // ─────────────────────────────────────────────
  // CONTROLADORES: VIGENCIA DE DOCUMENTACIÓN
  // ─────────────────────────────────────────────
  final _soatDateController = TextEditingController();
  final _tecnoDateController = TextEditingController();

  DateTime? _fechaVencimientoSoat;
  DateTime? _fechaVencimientoTecnomecanica;

  bool _isLoading = false;
  String? _uploadStatus;

  // ─────────────────────────────────────────────
  // VERIFICACIÓN DE PLACA
  // ─────────────────────────────────────────────
  bool _plateVerifying = false;
  String? _plateError;
  bool _plateAvailable = false;
  Timer? _plateDebounce;
  String? _plateAlertMessage;

  // ─────────────────────────────────────────────
  // IMÁGENES: TARJETA DE PROPIEDAD + 3 FOTOS
  // ─────────────────────────────────────────────
  XFile? _tarjetaPropiedadFile;
  String? _tarjetaPropiedadUrl;

  final List<XFile?> _photoFiles = [null, null, null];
  final List<String?> _photoUrls = [null, null, null];

  void _bindTouchOnBlur(FocusNode node, String key) {
    node.addListener(() {
      if (!node.hasFocus && mounted) {
        if (!_touched.contains(key)) {
          setState(() => _touched.add(key));
        }
      }
    });
  }

  AutovalidateMode _fieldValidateMode(String key) {
    return (_submittedOnce || _touched.contains(key))
        ? AutovalidateMode.always
        : AutovalidateMode.onUserInteraction;
  }

  bool _hasFieldError(String key, String? errorText) {
    if (errorText == null || errorText.isEmpty) return false;
    return _submittedOnce || _touched.contains(key);
  }

  @override
  void initState() {
    super.initState();
    _platesController.addListener(_onPlateChanged);
    _bindTouchOnBlur(_tipoFocus, 'tipo');
    _bindTouchOnBlur(_platesFocus, 'placa');
    _bindTouchOnBlur(_brandFocus, 'marca');
    _bindTouchOnBlur(_modelFocus, 'modelo');
    _bindTouchOnBlur(_yearFocus, 'anio');
    _bindTouchOnBlur(_colorFocus, 'color');

    if (widget.vehicleToEdit != null) {
      _loadEditData();
    }
  }

  void _loadEditData() {
    final v = widget.vehicleToEdit;
    _brandController.text = v['marca'] ?? '';
    _modelController.text = v['modelo'] ?? '';
    _platesController.text = v['placa'] ?? '';
    _colorController.text = v['color'] ?? '';
    _yearController.text = v['anio']?.toString() ?? '';

    final rawType = v['tipoVehiculo']?.toString().trim();
    if (rawType != null && rawType.isNotEmpty) {
      final matched = _suggestedVehicleTypes.where(
        (t) => t.toLowerCase() == rawType.toLowerCase(),
      );
      _vehicleTypeController.text = matched.isNotEmpty ? matched.first : rawType;
    } else {
      _vehicleTypeController.text = 'Automóvil';
    }

    // Cargar fecha SOAT
    if (v['fechaVencimientoSoat'] != null) {
      try {
        final dt = DateTime.parse(v['fechaVencimientoSoat']).toLocal();
        _fechaVencimientoSoat = dt;
        _soatDateController.text =
            '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      } catch (_) {}
    }

    // Cargar fecha Tecnomecánica
    final rawTecno = v['fechaVencimientoTecnomecanica'] ?? v['fechaRevisionTecnicoMecanica'];
    if (rawTecno != null) {
      try {
        final dt = DateTime.parse(rawTecno).toLocal();
        _fechaVencimientoTecnomecanica = dt;
        _tecnoDateController.text =
            '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      } catch (_) {}
    }

    // Cargar URLs de imágenes existentes
    if (v['tarjetaPropiedad'] != null && v['tarjetaPropiedad'].toString().isNotEmpty) {
      _tarjetaPropiedadUrl = v['tarjetaPropiedad'].toString();
    }

    final fotos = v['fotos'];
    if (fotos is List) {
      for (int i = 0; i < fotos.length && i < 3; i++) {
        if (fotos[i] != null && fotos[i].toString().isNotEmpty) {
          _photoUrls[i] = fotos[i].toString();
        }
      }
    }

    // En modo edición, la placa ya existe así que no necesitamos verificar
    if (_platesController.text.isNotEmpty) {
      _plateAvailable = true;
    }
  }

  @override
  void dispose() {
    _platesController.removeListener(_onPlateChanged);
    _brandController.dispose();
    _modelController.dispose();
    _platesController.dispose();
    _colorController.dispose();
    _yearController.dispose();
    _vehicleTypeController.dispose();
    _tipoFocus.dispose();
    _platesFocus.dispose();
    _brandFocus.dispose();
    _modelFocus.dispose();
    _yearFocus.dispose();
    _colorFocus.dispose();
    _soatDateController.dispose();
    _tecnoDateController.dispose();
    _plateDebounce?.cancel();
    super.dispose();
  }

  // ─────────────────────────────────────────────
  // VERIFICACIÓN DE PLACA EN TIEMPO REAL
  // ─────────────────────────────────────────────
  String? get _editingVehicleId {
    final v = widget.vehicleToEdit;
    if (v == null) return null;
    final id = (v['_id'] ?? v['id'])?.toString();
    return (id == null || id.isEmpty) ? null : id;
  }

  void _onPlateChanged() {
    final placa = VehicleValidators.normalizePlaca(_platesController.text);
    final isEditing = widget.vehicleToEdit != null;

    // Si estamos editando y la placa no cambió, no verificar
    if (isEditing) {
      final originalPlaca = VehicleValidators.normalizePlaca(widget.vehicleToEdit['placa']?.toString());
      if (placa == originalPlaca) {
        _plateDebounce?.cancel();
        setState(() {
          _plateError = null;
          _plateAvailable = true;
          _plateVerifying = false;
          _plateAlertMessage = null;
        });
        return;
      }
    }

    if (placa.length < 6) {
      _plateDebounce?.cancel();
      setState(() {
        _plateError = null;
        _plateAvailable = false;
        _plateVerifying = false;
        _plateAlertMessage = null;
      });
      return;
    }

    final formatError = VehicleValidators.validatePlaca(placa);
    if (formatError != null) {
      _plateDebounce?.cancel();
      setState(() {
        _plateError = formatError;
        _plateAvailable = false;
        _plateVerifying = false;
        _plateAlertMessage = _plateError;
      });
      return;
    }

    setState(() {
      _plateVerifying = true;
      _plateError = null;
      _plateAvailable = false;
      _plateAlertMessage = null;
    });

    _plateDebounce?.cancel();
    _plateDebounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final result = await VehiculoService.verificarPlaca(placa, excluirId: _editingVehicleId);
        // Si el usuario siguió escribiendo, esta respuesta ya no aplica
        if (!mounted || VehicleValidators.normalizePlaca(_platesController.text) != placa) return;
        final existe = result['existe'] == true;
        // Reutilizar una placa vendida solo aplica al registrar, nunca al editar (igual que la web y el backend)
        final permitido = result['permitido'] == true && !isEditing;

        if (existe && !permitido) {
          setState(() {
            _plateError = result['mensaje'] ?? 'Esta placa ya está registrada.';
            _plateAvailable = false;
            _plateAlertMessage = _plateError;
          });
        } else if (existe && permitido) {
          // Vehículo vendido, se puede reusar
          setState(() {
            _plateError = null;
            _plateAvailable = true;
            _plateAlertMessage = result['mensaje'];
          });
        } else {
          setState(() {
            _plateError = null;
            _plateAvailable = true;
            _plateAlertMessage = null;
          });
        }
      } catch (e) {
        if (!mounted) return;
        debugPrint('Error verificando placa: $e');
        final msg = e.toString().replaceAll('Exception: ', '');
        // Formato rechazado por el servidor: se muestra. Errores de red no bloquean aquí;
        // la placa se vuelve a validar al guardar.
        if (msg.toLowerCase().contains('placa')) {
          setState(() {
            _plateError = msg;
            _plateAvailable = false;
            _plateAlertMessage = msg;
          });
        }
      } finally {
        if (mounted && VehicleValidators.normalizePlaca(_platesController.text) == placa) {
          setState(() => _plateVerifying = false);
        }
      }
    });
  }

  // ─────────────────────────────────────────────
  // SELECTOR DE IMÁGENES (CÁMARA / GALERÍA)
  // ─────────────────────────────────────────────
  Future<void> _pickImage({
    required String title,
    required Function(XFile) onPicked,
  }) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _imageSourceButton(
                    icon: Icons.camera_alt_rounded,
                    label: 'Cámara',
                    onTap: () async {
                      Navigator.pop(ctx);
                      final file = await _imagePicker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 80,
                        maxWidth: 1200,
                      );
                      if (file != null) onPicked(file);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _imageSourceButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Galería',
                    onTap: () async {
                      Navigator.pop(ctx);
                      final file = await _imagePicker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 80,
                        maxWidth: 1200,
                      );
                      if (file != null) onPicked(file);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _imageSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderGray),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: AppColors.petrolBase),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SELECTOR DE FECHAS
  // ─────────────────────────────────────────────
  Future<void> _selectSoatDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final initial = _fechaVencimientoSoat != null && _fechaVencimientoSoat!.isAfter(today)
        ? _fechaVencimientoSoat!
        : tomorrow;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 15),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.petrolBase,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fechaVencimientoSoat = picked;
        _soatDateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _selectTecnoDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final initial = _fechaVencimientoTecnomecanica != null && _fechaVencimientoTecnomecanica!.isAfter(today)
        ? _fechaVencimientoTecnomecanica!
        : tomorrow;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 15),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.petrolBase,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fechaVencimientoTecnomecanica = picked;
        _tecnoDateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // ─────────────────────────────────────────────
  // GUARDAR / ACTUALIZAR VEHÍCULO
  // ─────────────────────────────────────────────
  Future<void> _submit() async {
    setState(() {
      _submittedOnce = true;
      _touched.addAll([
        'tipo',
        'placa',
        'marca',
        'modelo',
        'anio',
        'color',
        'soat',
        'tecno',
        'tarjeta',
        'fotos',
      ]);
    });

    final formOk = _formKey.currentState!.validate();
    final cantidadFotosCheck = List.generate(
      3,
      (i) => _photoFiles[i] != null || (_photoUrls[i] != null && _photoUrls[i]!.isNotEmpty),
    ).where((tiene) => tiene).length;
    final tarjetaErr = VehicleValidators.validateTarjetaPropiedad(
      tieneArchivo: _tarjetaPropiedadFile != null,
      url: _tarjetaPropiedadUrl,
    );
    final fotosErr = VehicleValidators.validateCantidadFotos(cantidadFotosCheck);

    if (!formOk || tarjetaErr != null || fotosErr != null) {
      final msg = tarjetaErr ?? fotosErr ?? 'Por favor completa y corrige los campos marcados en rojo.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(msg),
        ),
      );
      return;
    }

    // Verificar que la placa esté disponible
    if (_plateError != null && _plateError!.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(_plateError!),
        ),
      );
      return;
    }

    if (_plateVerifying) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.accentOrange,
          content: Text('Espera mientras se verifica la placa...'),
        ),
      );
      return;
    }

    final isEditing = widget.vehicleToEdit != null;

    // Mismas reglas que la web y el backend, comprobadas ANTES de subir imágenes a Cloudinary
    final cantidadFotos = List.generate(
      3,
      (i) => _photoFiles[i] != null || (_photoUrls[i] != null && _photoUrls[i]!.isNotEmpty),
    ).where((tiene) => tiene).length;

    final primerError = VehicleValidators.validateFechaVencimiento(_fechaVencimientoSoat, 'del SOAT') ??
        VehicleValidators.validateFechaVencimiento(_fechaVencimientoTecnomecanica, 'de la tecnomecánica') ??
        VehicleValidators.validateTarjetaPropiedad(
          tieneArchivo: _tarjetaPropiedadFile != null,
          url: _tarjetaPropiedadUrl,
        ) ??
        VehicleValidators.validateCantidadFotos(cantidadFotos);

    if (primerError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(primerError),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadStatus = 'Verificando placa...';
    });

    try {
      // Re-verificar la placa en el servidor: otro usuario pudo registrarla mientras se llenaba el formulario
      final placaNormalizada = VehicleValidators.normalizePlaca(_platesController.text);
      final placaOriginal = VehicleValidators.normalizePlaca(widget.vehicleToEdit?['placa']?.toString());
      if (!isEditing || placaNormalizada != placaOriginal) {
        final check = await VehiculoService.verificarPlaca(placaNormalizada, excluirId: _editingVehicleId);
        final existe = check['existe'] == true;
        final permitidoPorVenta = !isEditing && check['permitido'] == true;
        if (existe && !permitidoPorVenta) {
          final mensaje =
              (check['mensaje'] ?? 'La placa ingresada ya se encuentra registrada en otro vehículo.').toString();
          if (mounted) {
            setState(() {
              _plateError = mensaje;
              _plateAvailable = false;
              _plateAlertMessage = mensaje;
            });
          }
          throw Exception(mensaje);
        }
      }

      final usuarioId = await AuthService.obtenerUsuarioId();
      if (usuarioId == null) throw Exception('No hay usuario activo en sesión.');

      // Extracción segura del clienteId
      String? clienteId;
      if (isEditing) {
        final c = widget.vehicleToEdit['cliente'];
        if (c is Map) {
          clienteId = (c['_id'] ?? c['id'])?.toString();
        } else if (c != null) {
          clienteId = c.toString();
        }
      }
      clienteId ??= usuarioId;

      // ── SUBIR IMÁGENES A CLOUDINARY ──
      String? tarjetaPropiedadFinalUrl = _tarjetaPropiedadUrl;
      List<String> fotosFinalUrls = List.from(_photoUrls.map((u) => u ?? ''));

      // Tarjeta de propiedad
      if (_tarjetaPropiedadFile != null) {
        setState(() => _uploadStatus = 'Subiendo tarjeta de propiedad...');
        tarjetaPropiedadFinalUrl = await CloudinaryService.subirImagen(
          _tarjetaPropiedadFile!,
          folder: 'vehiculos/tarjetas',
        );
      }

      // Fotos del vehículo
      for (int i = 0; i < 3; i++) {
        if (_photoFiles[i] != null) {
          setState(() => _uploadStatus = 'Subiendo foto ${i + 1} de 3...');
          fotosFinalUrls[i] = await CloudinaryService.subirImagen(
            _photoFiles[i]!,
            folder: 'vehiculos/fotos',
          );
        }
      }

      setState(() => _uploadStatus = 'Guardando vehículo...');

      final vehiculoData = <String, dynamic>{
        'cliente': clienteId,
        'marca': _brandController.text.trim(),
        'modelo': _modelController.text.trim(),
        'placa': placaNormalizada,
        'color': _colorController.text.trim(),
        'anio': int.parse(_yearController.text.trim()),
        'tipoVehiculo': _vehicleTypeController.text.trim().isNotEmpty
            ? _vehicleTypeController.text.trim()
            : 'Automóvil',
        if (_fechaVencimientoSoat != null)
          'fechaVencimientoSoat': _fechaVencimientoSoat!.toIso8601String(),
        if (_fechaVencimientoTecnomecanica != null) ...{
          'fechaVencimientoTecnomecanica': _fechaVencimientoTecnomecanica!.toIso8601String(),
          'fechaRevisionTecnicoMecanica': _fechaVencimientoTecnomecanica!.toIso8601String(),
        },
        'numeroPuertas': widget.vehicleToEdit?['numeroPuertas'] ?? 4,
        'tipoCombustible': widget.vehicleToEdit?['tipoCombustible'] ?? 'Gasolina',
        'estadoSeguro': widget.vehicleToEdit?['estadoSeguro'] ?? 'Activo',
        'companiaAseguradora': widget.vehicleToEdit?['companiaAseguradora'] ?? 'N/A',
        'estado': true,
      };

      // Agregar imágenes al payload exactamente igual que la versión web
      if (tarjetaPropiedadFinalUrl != null && tarjetaPropiedadFinalUrl.isNotEmpty) {
        vehiculoData['tarjetaPropiedad'] = tarjetaPropiedadFinalUrl;
      }

      final fotosNoVacias = fotosFinalUrls.where((u) => u.isNotEmpty).toList();
      if (fotosNoVacias.isNotEmpty) {
        vehiculoData['fotos'] = fotosNoVacias;
        vehiculoData['foto'] = fotosNoVacias.first;
      }
      if (fotosFinalUrls.isNotEmpty && fotosFinalUrls[0].isNotEmpty) {
        vehiculoData['foto1'] = fotosFinalUrls[0];
      }
      if (fotosFinalUrls.length > 1 && fotosFinalUrls[1].isNotEmpty) {
        vehiculoData['foto2'] = fotosFinalUrls[1];
      }
      if (fotosFinalUrls.length > 2 && fotosFinalUrls[2].isNotEmpty) {
        vehiculoData['foto3'] = fotosFinalUrls[2];
      }

      // Si existe un número de chasis real en el vehículo a editar, preservarlo; de lo contrario generar VIN como en la web
      final chasisExistente = widget.vehicleToEdit?['numeroChasis']?.toString();
      if (chasisExistente != null && chasisExistente.isNotEmpty && chasisExistente != '00000') {
        vehiculoData['numeroChasis'] = chasisExistente;
      } else {
        vehiculoData['numeroChasis'] = 'VIN-${DateTime.now().millisecondsSinceEpoch}';
      }

      if (isEditing) {
        final id = (widget.vehicleToEdit['_id'] ?? widget.vehicleToEdit['id'])?.toString();
        if (id == null || id.isEmpty) {
          throw Exception('No se encontró el identificador del vehículo a editar.');
        }
        await VehiculoService.update(id, vehiculoData);
      } else {
        await VehiculoService.crear(vehiculoData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.success,
            content: Text(isEditing
                ? 'Vehículo actualizado exitosamente.'
                : 'Vehículo registrado exitosamente.'),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.danger,
            content: Text(e.toString().replaceAll('Exception: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _uploadStatus = null;
        });
      }
    }
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    final lower = title.toLowerCase();
    IconData icon = Icons.directions_car_filled_rounded;
    if (lower.contains('document') || lower.contains('vigencia')) {
      icon = Icons.verified_user_rounded;
    } else if (lower.contains('foto') || lower.contains('evidencia') || lower.contains('tarjeta')) {
      icon = Icons.photo_camera_rounded;
    }
    return McFormSectionHeader(
      title: title,
      subtitle: subtitle,
      icon: icon,
    );
  }

  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: McColors.border, width: 1),
        boxShadow: McColors.softCardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String labelText,
    String? hintText,
    required IconData prefixIcon,
    bool isRequired = true,
    Widget? suffixIcon,
    bool isError = false,
  }) {
    final label = isRequired
        ? RichText(
            text: TextSpan(
              text: labelText,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isError ? McColors.danger : McColors.textSecondary,
              ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: McColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          )
        : null;

    return mcFormInputDecoration(
      labelText: isRequired ? null : labelText,
      label: label,
      hintText: hintText,
      prefixIcon: prefixIcon,
      iconColor: isError ? McColors.danger : McColors.petrolBase,
      suffixIcon: suffixIcon,
      borderColor: isError ? McColors.danger : null,
    ).copyWith(
      fillColor: isError ? const Color(0xFFFFF5F6) : const Color(0xFFF7FAFB),
    );
  }

  Future<void> _openPreviewZoom({
    required String title,
    XFile? file,
    String? url,
  }) async {
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await showMcImageZoomDialog(
        context,
        title: title,
        imageProvider: MemoryImage(Uint8List.fromList(bytes)),
      );
      return;
    }
    if (url != null && url.isNotEmpty) {
      await showMcImageZoomDialog(
        context,
        title: title,
        imageUrl: url,
      );
    }
  }

  // ─────────────────────────────────────────────
  // WIDGET DE IMAGEN (TARJETA / FOTOS)
  // ─────────────────────────────────────────────
  Widget _buildImagePicker({
    required String label,
    XFile? file,
    String? url,
    required VoidCallback onTap,
    VoidCallback? onRemove,
    bool isRequired = false,
    bool hasError = false,
  }) {
    final hasImage = file != null || (url != null && url.isNotEmpty);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 140,
        decoration: BoxDecoration(
          color: hasError
              ? const Color(0xFFFFF5F6)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError
                ? McColors.danger
                : (hasImage ? AppColors.success.withValues(alpha: 0.6) : AppColors.borderGray),
            width: (hasError || hasImage) ? 2 : 1,
          ),
        ),
        child: hasImage
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: file != null
                        ? FutureBuilder<List<int>>(
                            future: file.readAsBytes(),
                            builder: (ctx, snap) {
                              if (snap.hasData) {
                                return Image.memory(
                                  Uint8List.fromList(snap.data!),
                                  fit: BoxFit.cover,
                                );
                              }
                              return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                            },
                          )
                        : Image.network(
                            url!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.broken_image, color: AppColors.slateGray, size: 36),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: GestureDetector(
                      onTap: () => _openPreviewZoom(
                        title: label,
                        file: file,
                        url: url,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: McColors.bgDeep.withValues(alpha: 0.84),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: McColors.accent.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_in_rounded, color: McColors.accent, size: 14),
                            SizedBox(width: 3),
                            Text(
                              'Zoom',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (onRemove != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onRemove,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: McColors.petrolPale,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_rounded,
                      size: 22,
                      color: McColors.petrolBase,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: label,
                        style: const TextStyle(
                          fontFamily: 'Arial',
                          fontSize: 12.2,
                          fontWeight: FontWeight.w700,
                          color: McColors.textPrimary,
                        ),
                        children: isRequired
                            ? const [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(
                                    color: McColors.danger,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Toca para cargar',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: McColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // PLATE STATUS INDICATOR
  // ─────────────────────────────────────────────
  Widget? _buildPlateStatus() {
    if (_plateVerifying) {
      return const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentOrange),
            ),
            SizedBox(width: 8),
            Text(
              'Verificando placa...',
              style: TextStyle(fontSize: 12, color: AppColors.accentOrange, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    if (_plateError != null && _plateError!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline, size: 14, color: AppColors.danger),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _plateError!,
                style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    if (_plateAvailable && _platesController.text.trim().length >= 6) {
      return const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Icon(Icons.check_circle, size: 14, color: AppColors.success),
            SizedBox(width: 6),
            Text(
              'Placa disponible ✓',
              style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.vehicleToEdit != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildMcFormAppBar(
        context,
        title: isEditing ? 'Editar Vehículo' : 'Registrar Vehículo',
        subtitle: 'Ficha técnica, vigencias y fotos del auto',
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Form(
                key: _formKey,
                autovalidateMode: _submittedOnce
                    ? AutovalidateMode.always
                    : AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero dinámico con vista previa de placa
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: McColors.heroGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: McColors.heroShadow(),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const McEyebrow(text: 'Registro vehicular'),
                                const SizedBox(height: 5),
                                Text(
                                  isEditing
                                      ? 'Actualiza tu vehículo'
                                      : 'Agrega tu vehículo',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Los campos con * son obligatorios.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _platesController,
                            builder: (_, value, __) {
                              final placaText = value.text.trim().isEmpty
                                  ? 'ABC-123'
                                  : value.text.trim().toUpperCase();
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: McColors.accent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: McColors.bgDeep,
                                    width: 2,
                                  ),
                                  boxShadow: McColors.accentShadow(),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      placaText,
                                      style: const TextStyle(
                                        color: McColors.bgDeep,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                    const Text(
                                      'COLOMBIA',
                                      style: TextStyle(
                                        color: McColors.bgDeep,
                                        fontSize: 7.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // ═══════════════════════════════════════════
                    // ALERTA DE PLACA DUPLICADA
                    // ═══════════════════════════════════════════
                    if (_plateAlertMessage != null && _plateAlertMessage!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _plateError != null ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _plateError != null ? const Color(0xFFFECACA) : const Color(0xFFFDE68A),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _plateError != null ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                              color: _plateError != null ? AppColors.danger : AppColors.accentOrange,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _plateAlertMessage!,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _plateError != null ? const Color(0xFF991B1B) : const Color(0xFF92400E),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _plateAlertMessage = null),
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: _plateError != null ? const Color(0xFF991B1B) : const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Indicador de campos obligatorios
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Text(
                            'Los campos marcados con ',
                            style: TextStyle(fontSize: 12, color: AppColors.slateGray),
                          ),
                          Text(
                            '*',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.danger,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' son obligatorios.',
                            style: TextStyle(fontSize: 12, color: AppColors.slateGray),
                          ),
                        ],
                      ),
                    ),

                    // ═══════════════════════════════════════════
                    // SECCIÓN 1: DATOS BÁSICOS DEL VEHÍCULO
                    // ═══════════════════════════════════════════
                    _buildSectionHeader(
                      'Datos Básicos del Vehículo',
                      'Información principal de identificación del vehículo',
                    ),
                    const SizedBox(height: 12),
                    _buildCardContainer(
                      children: [
                        // 1. TIPO DE VEHÍCULO (SELECCIONABLE O PERSONALIZADO)
                        TextFormField(
                          controller: _vehicleTypeController,
                          focusNode: _tipoFocus,
                          autovalidateMode: _fieldValidateMode('tipo'),
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) => setState(() => _touched.add('tipo')),
                          decoration: _inputDecoration(
                            labelText: 'TIPO DE VEHÍCULO',
                            hintText: 'Selecciona o escribe el tipo (ej. Coupé)',
                            prefixIcon: Icons.commute_outlined,
                            isError: _hasFieldError(
                              'tipo',
                              VehicleValidators.validateTipo(_vehicleTypeController.text),
                            ),
                            suffixIcon: PopupMenuButton<String>(
                              tooltip: 'Ver tipos sugeridos',
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: McColors.petrolBase,
                                size: 24,
                              ),
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              onSelected: (val) {
                                setState(() {
                                  _vehicleTypeController.text = val;
                                  _vehicleTypeController.selection =
                                      TextSelection.collapsed(offset: val.length);
                                });
                              },
                              itemBuilder: (_) => _suggestedVehicleTypes
                                  .map(
                                    (tipo) => PopupMenuItem<String>(
                                      value: tipo,
                                      child: Row(
                                        children: [
                                          Icon(
                                            _vehicleTypeController.text
                                                        .trim()
                                                        .toLowerCase() ==
                                                    tipo.toLowerCase()
                                                ? Icons.check_circle_rounded
                                                : Icons.directions_car_outlined,
                                            size: 18,
                                            color: _vehicleTypeController.text
                                                        .trim()
                                                        .toLowerCase() ==
                                                    tipo.toLowerCase()
                                                ? McColors.accent
                                                : McColors.petrolBase,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            tipo,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: McColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          validator: VehicleValidators.validateTipo,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 34,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _suggestedVehicleTypes.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 7),
                            itemBuilder: (_, index) {
                              final tipo = _suggestedVehicleTypes[index];
                              final selected = _vehicleTypeController.text
                                      .trim()
                                      .toLowerCase() ==
                                  tipo.toLowerCase();
                              return McPressable(
                                onTap: () {
                                  setState(() {
                                    _vehicleTypeController.text = tipo;
                                    _vehicleTypeController.selection =
                                        TextSelection.collapsed(
                                      offset: tipo.length,
                                    );
                                  });
                                },
                                pressedScale: 0.94,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? McColors.bgDeep
                                        : McColors.petrolTint,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: selected
                                          ? McColors.accent
                                          : McColors.border,
                                      width: selected ? 1.3 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    tipo,
                                    style: TextStyle(
                                      fontSize: 11.8,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : McColors.petrolBase,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 2. PLACA (SEGUNDO - CON VERIFICACIÓN)
                        TextFormField(
                          controller: _platesController,
                          focusNode: _platesFocus,
                          autovalidateMode: _fieldValidateMode('placa'),
                          onChanged: (_) => setState(() => _touched.add('placa')),
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                            LengthLimitingTextInputFormatter(6),
                            TextInputFormatter.withFunction(
                              (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
                            ),
                          ],
                          decoration: _inputDecoration(
                            labelText: 'PLACA',
                            hintText: 'Ej. ABC123 o ABC12D',
                            prefixIcon: Icons.confirmation_number_outlined,
                            isError: _hasFieldError(
                                  'placa',
                                  VehicleValidators.validatePlaca(_platesController.text),
                                ) ||
                                (_plateError != null && _plateError!.isNotEmpty),
                            suffixIcon: _plateVerifying
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentOrange),
                                    ),
                                  )
                                : _plateAvailable && _platesController.text.trim().length >= 6
                                    ? const Icon(Icons.check_circle, color: AppColors.success, size: 22)
                                    : _plateError != null
                                        ? const Icon(Icons.cancel, color: AppColors.danger, size: 22)
                                        : null,
                          ),
                          validator: (v) =>
                              VehicleValidators.validatePlaca(v) ?? _plateError,
                        ),
                        // Plate verification status
                        if (_buildPlateStatus() != null) _buildPlateStatus()!,
                        const SizedBox(height: 14),

                        // 3. MARCA
                        TextFormField(
                          controller: _brandController,
                          focusNode: _brandFocus,
                          autovalidateMode: _fieldValidateMode('marca'),
                          onChanged: (_) => setState(() => _touched.add('marca')),
                          decoration: _inputDecoration(
                            labelText: 'MARCA',
                            hintText: 'Ej. Toyota, Chevrolet, Mazda',
                            prefixIcon: Icons.directions_car_outlined,
                            isError: _hasFieldError(
                              'marca',
                              VehicleValidators.validateMarca(_brandController.text),
                            ),
                          ),
                          validator: VehicleValidators.validateMarca,
                        ),
                        const SizedBox(height: 14),

                        // 4. MODELO
                        TextFormField(
                          controller: _modelController,
                          focusNode: _modelFocus,
                          autovalidateMode: _fieldValidateMode('modelo'),
                          onChanged: (_) => setState(() => _touched.add('modelo')),
                          decoration: _inputDecoration(
                            labelText: 'MODELO',
                            hintText: 'Ej. Corolla, Tracker, Mazda 3',
                            prefixIcon: Icons.car_rental_outlined,
                            isError: _hasFieldError(
                              'modelo',
                              VehicleValidators.validateModelo(_modelController.text),
                            ),
                          ),
                          validator: VehicleValidators.validateModelo,
                        ),
                        const SizedBox(height: 14),

                        // 5. AÑO
                        TextFormField(
                          controller: _yearController,
                          focusNode: _yearFocus,
                          autovalidateMode: _fieldValidateMode('anio'),
                          onChanged: (_) => setState(() => _touched.add('anio')),
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration(
                            labelText: 'AÑO',
                            hintText: 'Ej. 2024',
                            prefixIcon: Icons.calendar_today_outlined,
                            isError: _hasFieldError(
                              'anio',
                              VehicleValidators.validateAnio(_yearController.text),
                            ),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          validator: VehicleValidators.validateAnio,
                        ),
                        const SizedBox(height: 14),

                        // 6. COLOR
                        TextFormField(
                          controller: _colorController,
                          focusNode: _colorFocus,
                          autovalidateMode: _fieldValidateMode('color'),
                          onChanged: (_) => setState(() => _touched.add('color')),
                          decoration: _inputDecoration(
                            labelText: 'COLOR',
                            hintText: 'Ej. Blanco, Negro, Gris',
                            prefixIcon: Icons.palette_outlined,
                            isError: _hasFieldError(
                              'color',
                              VehicleValidators.validateColor(_colorController.text),
                            ),
                          ),
                          validator: VehicleValidators.validateColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    // SECCIÓN 2: TARJETA DE PROPIEDAD
                    // ═══════════════════════════════════════════
                    _buildSectionHeader(
                      'Tarjeta de Propiedad',
                      'Documento de tránsito obligatorio del vehículo',
                    ),
                    const SizedBox(height: 12),
                    _buildCardContainer(
                      children: [
                        Builder(
                          builder: (_) {
                            final tarjetaErr = VehicleValidators.validateTarjetaPropiedad(
                              tieneArchivo: _tarjetaPropiedadFile != null,
                              url: _tarjetaPropiedadUrl,
                            );
                            final showErr = _hasFieldError('tarjeta', tarjetaErr);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildImagePicker(
                                  label: 'Tarjeta de Propiedad',
                                  file: _tarjetaPropiedadFile,
                                  url: _tarjetaPropiedadUrl,
                                  isRequired: true,
                                  hasError: showErr,
                                  onTap: () => _pickImage(
                                    title: 'Subir Tarjeta de Propiedad',
                                    onPicked: (file) {
                                      setState(() {
                                        _touched.add('tarjeta');
                                        _tarjetaPropiedadFile = file;
                                        _tarjetaPropiedadUrl = null;
                                      });
                                    },
                                  ),
                                  onRemove: (_tarjetaPropiedadFile != null || _tarjetaPropiedadUrl != null)
                                      ? () => setState(() {
                                            _touched.add('tarjeta');
                                            _tarjetaPropiedadFile = null;
                                            _tarjetaPropiedadUrl = null;
                                          })
                                      : null,
                                ),
                                if (showErr && tarjetaErr != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8, left: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline_rounded, size: 15, color: McColors.danger),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            tarjetaErr,
                                            style: const TextStyle(
                                              color: McColors.danger,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    // SECCIÓN 3: FOTOS DEL VEHÍCULO
                    // ═══════════════════════════════════════════
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _buildSectionHeader(
                            'Fotos del Vehículo',
                            'Sube hasta 3 fotos para verificar el estado físico',
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrangeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_photoFiles.where((f) => f != null).length + _photoUrls.where((u) => u != null && u.isNotEmpty && !_photoFiles.asMap().entries.any((e) => e.value != null && _photoUrls.indexOf(u) == e.key)).length}/3',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCardContainer(
                      children: [
                        Builder(
                          builder: (_) {
                            final fotosCount = List.generate(
                              3,
                              (i) => _photoFiles[i] != null || (_photoUrls[i] != null && _photoUrls[i]!.isNotEmpty),
                            ).where((v) => v).length;
                            final fotosErr = VehicleValidators.validateCantidadFotos(fotosCount);
                            final showErr = _hasFieldError('fotos', fotosErr);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(3, (i) {
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          left: i == 0 ? 0 : 6,
                                          right: i == 2 ? 0 : 6,
                                        ),
                                        child: _buildImagePicker(
                                          label: 'Foto ${i + 1}',
                                          file: _photoFiles[i],
                                          url: _photoUrls[i],
                                          hasError: showErr && i == 0,
                                          onTap: () => _pickImage(
                                            title: 'Subir Foto ${i + 1}',
                                            onPicked: (file) {
                                              setState(() {
                                                _touched.add('fotos');
                                                _photoFiles[i] = file;
                                                _photoUrls[i] = null;
                                              });
                                            },
                                          ),
                                          onRemove: (_photoFiles[i] != null || (_photoUrls[i] != null && _photoUrls[i]!.isNotEmpty))
                                              ? () => setState(() {
                                                    _touched.add('fotos');
                                                    _photoFiles[i] = null;
                                                    _photoUrls[i] = null;
                                                  })
                                              : null,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                if (showErr && fotosErr != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10, left: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline_rounded, size: 15, color: McColors.danger),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            fotosErr,
                                            style: const TextStyle(
                                              color: McColors.danger,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════
                    // SECCIÓN 4: VIGENCIA DE DOCUMENTACIÓN
                    // ═══════════════════════════════════════════
                    _buildSectionHeader(
                      'Vigencia de Documentación',
                      'Fechas de vencimiento legal del SOAT y de la tecnomecánica',
                    ),
                    const SizedBox(height: 12),
                    _buildCardContainer(
                      children: [
                        // FECHA VENCIMIENTO SOAT
                        GestureDetector(
                          onTap: () async {
                            await _selectSoatDate();
                            if (mounted) setState(() => _touched.add('soat'));
                          },
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _soatDateController,
                              autovalidateMode: _fieldValidateMode('soat'),
                              decoration: _inputDecoration(
                                labelText: 'FECHA VENCIMIENTO DEL SOAT',
                                hintText: 'Seleccionar fecha',
                                prefixIcon: Icons.event_available_outlined,
                                isRequired: true,
                                isError: _hasFieldError(
                                  'soat',
                                  VehicleValidators.validateFechaVencimiento(_fechaVencimientoSoat, 'del SOAT'),
                                ),
                              ),
                              validator: (_) =>
                                  VehicleValidators.validateFechaVencimiento(_fechaVencimientoSoat, 'del SOAT'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // FECHA VENCIMIENTO TECNOMECÁNICA
                        GestureDetector(
                          onTap: () async {
                            await _selectTecnoDate();
                            if (mounted) setState(() => _touched.add('tecno'));
                          },
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _tecnoDateController,
                              autovalidateMode: _fieldValidateMode('tecno'),
                              decoration: _inputDecoration(
                                labelText: 'FECHA VENCIMIENTO TECNOMECÁNICA',
                                hintText: 'Seleccionar fecha',
                                prefixIcon: Icons.event_available_outlined,
                                isRequired: true,
                                isError: _hasFieldError(
                                  'tecno',
                                  VehicleValidators.validateFechaVencimiento(
                                    _fechaVencimientoTecnomecanica,
                                    'de la tecnomecánica',
                                  ),
                                ),
                              ),
                              validator: (_) => VehicleValidators.validateFechaVencimiento(
                                _fechaVencimientoTecnomecanica,
                                'de la tecnomecánica',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ═══════════════════════════════════════════
                    // BOTÓN GUARDAR
                    // ═══════════════════════════════════════════
                    McPillButton(
                      label: isEditing ? 'Guardar Cambios' : 'Registrar Vehículo',
                      icon: isEditing ? Icons.check_rounded : Icons.north_east_rounded,
                      isLoading: _isLoading,
                      onTap: (_isLoading ||
                              _plateVerifying ||
                              (_plateError != null && _plateError!.isNotEmpty))
                          ? null
                          : _submit,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ── OVERLAY DE CARGA ──
            if (_isLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.petrolBase),
                        const SizedBox(height: 16),
                        Text(
                          _uploadStatus ?? 'Procesando...',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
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