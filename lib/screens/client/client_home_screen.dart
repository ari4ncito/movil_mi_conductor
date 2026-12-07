import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../client/services/searching_driver_screen.dart';
import '../../models/vehicle.dart';
import '../../models/solicitud.dart';
import '../../services/http_client.dart';
import '../../services/solicitud_service.dart';
import '../../services/auth_service.dart';
import '../../services/cliente_service.dart';
import '../../services/vehiculo_service.dart';
import 'vehicles/add_vehicle_screen.dart';
import '../../services/geocoding_service.dart';
import '../../theme/mc_theme.dart';
import '../../widgets/address_verification_field.dart';
import '../../widgets/mc_ui.dart';

class AppColors {
  static const Color petrol = McColors.petrolBase;
  static const Color petrolDark = McColors.bgDeep;
  static const Color petrolLight = McColors.petrolLight;
  static const Color petrolPale = McColors.petrolPale;
  static const Color slate = McColors.textSecondary;
  static const Color background = McColors.background;
  static const Color cardBackground = Colors.white;
  static const Color border = McColors.border;
  static const Color textPrimary = McColors.textPrimary;
  static const Color textSecondary = McColors.textSecondary;
  static const Color accent = McColors.accent;
  static const Color accentDark = McColors.accentDeep;
  static const Color accentSoft = McColors.accentSoft;
  static const Color danger = McColors.danger;
}

class ClientHomeScreen extends StatefulWidget {
  final String? clienteId;
  final String? codigo;
  final String? correoCliente;
  final String? tipoServicio;
  final String? descripcionSolicitud;
  final DateTime? fechaProgramada;
  final String? prioridad;
  final SolicitudService? solicitudService;

  const ClientHomeScreen({
    super.key,
    this.clienteId,
    this.codigo,
    this.correoCliente,
    this.tipoServicio,
    this.descripcionSolicitud,
    this.fechaProgramada,
    this.prioridad,
    this.solicitudService,
  });

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final Set<String> _touched = {};
  bool _submittedOnce = false;
  GeocodingResult? _originGeocoding;
  GeocodingResult? _destinationGeocoding;

  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;

  bool _isLoading = true;
  bool _isCreatingSolicitud = false;
  String? _errorMessage;

  String? _clienteId;
  String? _correoCliente;

  late final SolicitudService _solicitudService =
      widget.solicitudService ?? SolicitudService();

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && mounted) {
        setState(() => _touched.add('name'));
      }
    });
    _phoneFocus.addListener(() {
      if (!_phoneFocus.hasFocus && mounted) {
        setState(() => _touched.add('phone'));
      }
    });
    _cargarDatos();
  }

  Future<void> _cargarDatos({String? selectVehicleId}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Obtener datos del usuario autenticado guardados en sesión
      final usuario = await AuthService.obtenerUsuario();
      if (usuario != null) {
        final nombreUsuario =
            '${usuario['nombre'] ?? ''} ${usuario['apellido'] ?? ''}'.trim();
        if (nombreUsuario.isNotEmpty) {
          _nameController.text = nombreUsuario;
        }
        if (usuario['correo'] != null) {
          _correoCliente = usuario['correo'].toString();
        }
        if (usuario['telefono'] != null &&
            usuario['telefono'].toString().isNotEmpty) {
          _phoneController.text = usuario['telefono'].toString();
        }
      }

      // 2. Obtener datos completos del cliente autenticado desde la API
      final cliente = await ClienteService.obtenerClienteActual();
      if (cliente != null) {
        _clienteId = cliente['_id']?.toString();
        final u = cliente['usuario'];
        if (u is Map) {
          final nombreCompleto =
              '${u['nombre'] ?? ''} ${u['apellido'] ?? ''}'.trim();
          if (nombreCompleto.isNotEmpty) {
            _nameController.text = nombreCompleto;
          }
          if (u['telefono'] != null && u['telefono'].toString().isNotEmpty) {
            _phoneController.text = u['telefono'].toString();
          }
          if (u['correo'] != null) {
            _correoCliente = u['correo'].toString();
          }
        }
      } else if (widget.clienteId != null && widget.clienteId!.isNotEmpty) {
        _clienteId = widget.clienteId;
      }

      // 3. Obtener ÚNICAMENTE los vehículos asociados al cliente autenticado
      if (_clienteId != null && _clienteId!.isNotEmpty) {
        final vehiculosRaw =
            await VehiculoService.obtenerPorCliente(_clienteId!);
        _vehicles = vehiculosRaw
            .whereType<Map>()
            .map((item) => Vehicle.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        if (_vehicles.isNotEmpty) {
          if (selectVehicleId != null) {
            _selectedVehicle = _vehicles.firstWhere(
              (v) => v.id == selectVehicleId,
              orElse: () => _vehicles.first,
            );
          } else if (_selectedVehicle != null) {
            final match = _vehicles.where((v) => v.id == _selectedVehicle!.id);
            _selectedVehicle =
                match.isNotEmpty ? match.first : _vehicles.first;
          } else {
            _selectedVehicle = _vehicles.first;
          }
        } else {
          _selectedVehicle = null;
        }
      } else {
        _vehicles = [];
        _selectedVehicle = null;
      }
    } catch (e) {
      _errorMessage =
          'No se pudieron cargar los vehículos. Por favor intenta de nuevo.';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _registrarVehiculo() async {
    final resultado = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddVehicleScreen()),
    );

    if (resultado != null && resultado != false && mounted) {
      String? nuevoId;
      if (resultado is Map && resultado['_id'] != null) {
        nuevoId = resultado['_id'].toString();
      } else if (resultado is Vehicle) {
        nuevoId = resultado.id;
      }
      await _cargarDatos(selectVehicleId: nuevoId);
    }
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  String? _validateName(String? val) {
    final nombre = val?.trim() ?? '';
    if (nombre.isEmpty) {
      return 'Por favor ingresa tu nombre completo';
    }
    if (nombre.length < 3) {
      return 'El nombre es muy corto (mín. 3 letras)';
    }
    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$').hasMatch(nombre)) {
      return 'El nombre solo debe contener letras';
    }
    return null;
  }

  String? _validatePhone(String? val) {
    final phone = val?.trim() ?? '';
    if (phone.isEmpty) {
      return 'Por favor ingresa tu número telefónico';
    }
    if (!RegExp(r'^3\d{9}$').hasMatch(phone)) {
      return 'Ingresa un celular válido de 10 dígitos (ej. 3001234567)';
    }
    return null;
  }

  bool _hasError(String key, String? Function() validator) {
    if (!_submittedOnce && !_touched.contains(key)) return false;
    return validator() != null;
  }

  Future<void> _createSolicitud() async {
    setState(() {
      _submittedOnce = true;
      _touched.addAll(['name', 'phone', 'vehicle', 'origin', 'destination']);
    });
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_vehicles.isEmpty) {
      _showMessage(
        'No tienes vehículos registrados. Por favor registra uno antes de continuar.',
      );
      return;
    }

    if (_selectedVehicle == null) {
      _showMessage('Por favor selecciona un vehículo');
      return;
    }

    final origin = _originController.text.trim();
    final destination = _destinationController.text.trim();

    if (destination.toLowerCase() == origin.toLowerCase()) {
      _showMessage('El destino no puede ser igual al origen.');
      return;
    }

    if (_originGeocoding?.state == GeocodingState.notFound) {
      _showMessage(
        'El lugar de origen no fue localizado en la malla vial oficial. Por favor revisa la dirección.',
      );
      return;
    }

    if (_destinationGeocoding?.state == GeocodingState.notFound) {
      _showMessage(
        'El lugar de destino no fue localizado en la malla vial oficial. Por favor revisa la dirección.',
      );
      return;
    }

    final clienteId = _clienteId ?? widget.clienteId?.trim();
    if (clienteId == null || clienteId.isEmpty) {
      _showMessage(
        'No se puede solicitar el viaje: no se encontró la sesión de cliente válida.',
      );
      return;
    }

    setState(() => _isCreatingSolicitud = true);

    try {
      final now = DateTime.now();
      final codigoGenerado =
          'SOL-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(7)}';

      final solicitud = await _solicitudService.crearSolicitud(
        Solicitud(
          cliente: clienteId,
          codigo: widget.codigo ?? codigoGenerado,
          correoCliente:
              _correoCliente ?? widget.correoCliente ?? 'cliente@miconductor.com',
          vehiculo: _selectedVehicle!.id,
          tipoServicio: widget.tipoServicio ?? 'Transporte Ejecutivo',
          descripcion:
              widget.descripcionSolicitud ??
              'Solicitud de viaje: $origin hacia $destination',
          origen: origin,
          destino: destination,
          fechaProgramada: widget.fechaProgramada ?? now,
          prioridad: widget.prioridad ?? 'MEDIA',
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => SearchingDriverScreen(solicitud: solicitud),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (e) {
      if (mounted) {
        _showMessage('No se pudo crear la solicitud. Intenta nuevamente.');
      }
    } finally {
      if (mounted) setState(() => _isCreatingSolicitud = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Color iconColor = AppColors.petrol,
    bool isError = false,
  }) {
    return mcFormInputDecoration(
      labelText: label,
      prefixIcon: icon,
      iconColor: iconColor,
      isError: isError,
    );
  }

  Widget _sectionLabel(String text, IconData icon) {
    return McFormSectionHeader(
      title: text,
      icon: icon,
    );
  }

  // Divisor sutil entre secciones del formulario
  Widget _sectionDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Divider(
        height: 1,
        thickness: 1,
        color: McColors.border.withValues(alpha: 0.9),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildMcFormAppBar(
        context,
        title: 'Solicitar Servicio',
        subtitle: 'Asigna un conductor verificado en minutos',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HERO — Encabezado estilo landing
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: McColors.heroGradient,
                  boxShadow: McColors.heroShadow(),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                McColors.accent.withValues(alpha: 0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const McBrandLogo(size: 48),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  McEyebrow(text: 'Conductor elegido'),
                                  SizedBox(height: 4),
                                  Text(
                                    'Solicita tu viaje',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Ruta en vivo y conductores verificados',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  McPulseDot(color: McColors.accent, size: 6),
                                  SizedBox(width: 5),
                                  Text(
                                    'En línea',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Título de sección
              const Text(
                'Información del Viaje',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.petrolDark,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Completa los datos para solicitar tu viaje',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),

              // Mensaje de error si la carga falla
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE8E8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF8B4B4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFC81E1E),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFFC81E1E),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _cargarDatos,
                        child: const Text(
                          'Reintentar',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC81E1E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Formulario
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.petrolDark.withOpacity(0.07),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _submittedOnce
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre y Apellidos
                      _sectionLabel('01 · Datos Personales', Icons.badge_outlined),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        autovalidateMode: (_submittedOnce || _touched.contains('name'))
                            ? AutovalidateMode.always
                            : AutovalidateMode.onUserInteraction,
                        onChanged: (_) => setState(() => _touched.add('name')),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _inputDecoration(
                          label: 'Nombre Completo',
                          icon: Icons.person_outline_rounded,
                          iconColor: McColors.petrolBase,
                          isError: _hasError('name', () => _validateName(_nameController.text)),
                        ),
                        validator: _validateName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        autovalidateMode: (_submittedOnce || _touched.contains('phone'))
                            ? AutovalidateMode.always
                            : AutovalidateMode.onUserInteraction,
                        onChanged: (_) => setState(() => _touched.add('phone')),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _inputDecoration(
                          label: 'Número Telefónico (Celular)',
                          icon: Icons.phone_outlined,
                          iconColor: McColors.accentDeep,
                          isError: _hasError('phone', () => _validatePhone(_phoneController.text)),
                        ),
                        validator: _validatePhone,
                      ),

                    _sectionDivider(),

                    // Selección de Vehículo
                    _sectionLabel(
                      '02 · Seleccionar Vehículo',
                      Icons.directions_car_filled_outlined,
                    ),
                    const SizedBox(height: 16),

                    if (_isLoading)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.petrol,
                            strokeWidth: 2.5,
                          ),
                        ),
                      )
                    else if (_vehicles.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: _submittedOnce
                              ? const Color(0xFFFFF5F6)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _submittedOnce
                                ? AppColors.danger
                                : AppColors.border,
                            width: _submittedOnce ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.petrolPale,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.directions_car_outlined,
                                color: AppColors.petrol,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No tienes vehículos registrados',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Registra tu vehículo para solicitar el viaje.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _registrarVehiculo,
                                icon: const Icon(
                                  Icons.add_rounded,
                                  size: 20,
                                  color: AppColors.petrol,
                                ),
                                label: const Text(
                                  'Registrar vehículo',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.petrol,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  side: const BorderSide(
                                    color: AppColors.petrol,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<Vehicle>(
                            initialValue: _selectedVehicle,
                            autovalidateMode: (_submittedOnce || _touched.contains('vehicle'))
                                ? AutovalidateMode.always
                                : AutovalidateMode.onUserInteraction,
                            style: const TextStyle(color: AppColors.textPrimary),
                            dropdownColor: AppColors.cardBackground,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.petrol,
                            ),
                            decoration: _inputDecoration(
                              label: 'Vehículo',
                              icon: Icons.directions_car_outlined,
                              iconColor: AppColors.petrol,
                              isError: (_submittedOnce || _touched.contains('vehicle')) &&
                                  _selectedVehicle == null,
                            ),
                            validator: (val) {
                              if (val == null) {
                                return 'Por favor selecciona un vehículo';
                              }
                              return null;
                            },
                            items: _vehicles.map((vehicle) {
                              final label = vehicle.model.isNotEmpty
                                  ? '${vehicle.brand} ${vehicle.model}'
                                  : vehicle.brand;
                              return DropdownMenuItem<Vehicle>(
                                value: vehicle,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.petrolPale,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        vehicle.plates,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.petrol,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedVehicle = value;
                              });
                            },
                            hint: const Text(
                              'Selecciona tu vehículo',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _registrarVehiculo,
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 16,
                                color: AppColors.petrol,
                              ),
                              label: const Text(
                                'Registrar otro vehículo',
                                style: TextStyle(
                                  color: AppColors.petrol,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                    _sectionDivider(),

                    // Origen y Destino
                    _sectionLabel(
                      '03 · Detalles del Viaje',
                      Icons.alt_route_outlined,
                    ),
                    const SizedBox(height: 16),
                    AddressVerificationField(
                      controller: _originController,
                      label: 'Lugar de Origen',
                      hint: 'Ej: Cl. 10 # 43E-15, Poblado',
                      icon: Icons.my_location,
                      iconColor: AppColors.slate,
                      forceValidate: _submittedOnce,
                      onResultChanged: (res) {
                        setState(() {
                          _originGeocoding = res;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    AddressVerificationField(
                      controller: _destinationController,
                      label: 'Lugar de Destino',
                      hint: 'Ej: Cra. 43A # 1-50, Envigado',
                      icon: Icons.location_pin,
                      iconColor: AppColors.accent,
                      forceValidate: _submittedOnce,
                      onResultChanged: (res) {
                        setState(() {
                          _destinationGeocoding = res;
                        });
                      },
                      validator: (val) {
                        final destination = val?.trim() ?? '';
                        if (destination.isNotEmpty &&
                            destination.toLowerCase() ==
                                _originController.text.trim().toLowerCase()) {
                          return 'El destino no puede ser igual al origen';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // Botón Solicitar Viaje estilo píldora landing
                    McPillButton(
                      label: 'Solicitar Viaje',
                      icon: Icons.north_east_rounded,
                      isLoading: _isCreatingSolicitud,
                      onTap: _isCreatingSolicitud ? null : _createSolicitud,
                    ),
                  ],
                ),
              ),
            ),

              const SizedBox(height: 18),



              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
