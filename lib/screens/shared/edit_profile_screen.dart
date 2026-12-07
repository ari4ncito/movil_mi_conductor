import 'dart:async';
import '../../services/conductor_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/auth_service.dart';
import '../../services/usuario_service.dart';
import '../../services/cliente_service.dart';
import '../../services/cloudinary_service.dart';
import '../../theme/mc_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/mc_ui.dart';

class AppColors {
  static const Color background = McColors.background;
  static const Color petrolDark = McColors.bgDeep;
  static const Color petrolBase = McColors.petrolBase;
  static const Color petrolLight = McColors.petrolLight;
  static const Color petrolPale = McColors.petrolPale;
  static const Color slateGray = McColors.textSecondary;
  static const Color borderGray = McColors.border;
  static const Color textPrimary = McColors.textPrimary;
  static const Color accentOrange = McColors.accent;
  static const Color white = Colors.white;
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _documentoController = TextEditingController();
  final _correoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();

  // Password change controllers
  final _passwordActualController = TextEditingController();
  final _nuevaPasswordController = TextEditingController();
  final _confirmarPasswordController = TextEditingController();

  // FocusNodes para validación inmediata al perder foco (blur)
  final _nombreFocus = FocusNode();
  final _apellidoFocus = FocusNode();
  final _correoFocus = FocusNode();
  final _telefonoFocus = FocusNode();
  final _direccionFocus = FocusNode();
  final _passwordActualFocus = FocusNode();
  final _nuevaPasswordFocus = FocusNode();
  final _confirmarPasswordFocus = FocusNode();

  final Set<String> _touched = {};
  bool _submittedOnce = false;

  String _tipoDocumento = 'CC';
  String _rol = '';
  String? _usuarioId;
  String? _clienteId;
  String? _conductorId;
  String? _fotoPerfil;
  bool _isUploadingPhoto = false;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _cambiarPassword = false;
  bool _obscurePasswordActual = true;
  bool _obscureNuevaPassword = true;
  bool _obscureConfirmarPassword = true;

  // Verificación de correo duplicado (mismo comportamiento que el registro y la web)
  String _correoOriginal = '';
  String? _correoDupError;
  bool _correoVerificando = false;
  Timer? _correoDebounce;

  bool get _esCliente => _rol == 'CLIENTE' || _rol == 'CLIENTES';

  String? _passwordActualError;
  String? _nuevaPasswordError;
  String? _confirmarPasswordError;

  final List<Map<String, String>> _tiposDocumento = const [
    {'value': 'CC', 'label': 'Cédula de Ciudadanía (CC)'},
    {'value': 'TI', 'label': 'Tarjeta de Identidad (TI)'},
    {'value': 'CE', 'label': 'Cédula de Extranjería (CE)'},
    {'value': 'PPT', 'label': 'Permiso por Protección Temporal (PPT)'},
    {'value': 'PA', 'label': 'Pasaporte'},
    {'value': 'PASAPORTE', 'label': 'Pasaporte'},
    {'value': 'PEP', 'label': 'PEP'},
    {'value': 'NIT', 'label': 'NIT'},
  ];

  @override
  void initState() {
    super.initState();
    _correoController.addListener(_onCorreoChanged);
    _bindBlurTouch(_nombreFocus, 'nombre');
    _bindBlurTouch(_apellidoFocus, 'apellido');
    _bindBlurTouch(_correoFocus, 'correo');
    _bindBlurTouch(_telefonoFocus, 'telefono');
    _bindBlurTouch(_direccionFocus, 'direccion');
    _passwordActualFocus.addListener(() {
      if (!_passwordActualFocus.hasFocus && mounted) {
        setState(() {
          _touched.add('passwordActual');
          _passwordActualError = AuthValidators.validateCurrentPassword(
            _passwordActualController.text,
          );
        });
      }
    });
    _nuevaPasswordFocus.addListener(() {
      if (!_nuevaPasswordFocus.hasFocus && mounted) {
        setState(() {
          _touched.add('nuevaPassword');
          _nuevaPasswordError = AuthValidators.validateNewPassword(
            _nuevaPasswordController.text,
          );
        });
      }
    });
    _confirmarPasswordFocus.addListener(() {
      if (!_confirmarPasswordFocus.hasFocus && mounted) {
        setState(() {
          _touched.add('confirmarPassword');
          _confirmarPasswordError = AuthValidators.validateConfirmPassword(
            _confirmarPasswordController.text,
            _nuevaPasswordController.text,
          );
        });
      }
    });
    _cargarDatos();
  }

  void _bindBlurTouch(FocusNode node, String key) {
    node.addListener(() {
      if (!node.hasFocus && mounted) {
        setState(() => _touched.add(key));
      }
    });
  }

  @override
  void dispose() {
    _correoDebounce?.cancel();
    _correoController.removeListener(_onCorreoChanged);
    _nombreFocus.dispose();
    _apellidoFocus.dispose();
    _correoFocus.dispose();
    _telefonoFocus.dispose();
    _direccionFocus.dispose();
    _passwordActualFocus.dispose();
    _nuevaPasswordFocus.dispose();
    _confirmarPasswordFocus.dispose();
    _nombreController.dispose();
    _apellidoController.dispose();
    _documentoController.dispose();
    _correoController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _passwordActualController.dispose();
    _nuevaPasswordController.dispose();
    _confirmarPasswordController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    try {
      final sessionUser = await AuthService.obtenerUsuario();
      if (!mounted) return;

      if (sessionUser != null) {
        _usuarioId = (sessionUser['_id'] ?? sessionUser['id'])?.toString();
        _rol = (sessionUser['rol'] is Map
                ? sessionUser['rol']['nombre']
                : sessionUser['rol'])
            ?.toString()
            .toUpperCase() ??
            '';

        // Pre-cargar con lo que está en sesión
        _nombreController.text = sessionUser['nombre']?.toString() ?? '';
        _apellidoController.text = sessionUser['apellido']?.toString() ?? '';
        _correoController.text = sessionUser['correo']?.toString() ?? '';
        _telefonoController.text = sessionUser['telefono']?.toString() ?? '';
        _documentoController.text = sessionUser['documento']?.toString() ?? '';
        final tipoDoc = sessionUser['tipoDocumento']?.toString().toUpperCase();
        _fotoPerfil = sessionUser['fotoPerfil']?.toString() ?? sessionUser['foto']?.toString();
        if (tipoDoc != null && _tiposDocumento.any((t) => t['value'] == tipoDoc)) {
          _tipoDocumento = tipoDoc;
        }

        // Consultar API para obtener información completa y fresca
        if (_usuarioId != null) {
          try {
            final freshUser = await UsuarioService.obtenerPorId(_usuarioId!);
            if (mounted) {
              _nombreController.text = freshUser['nombre']?.toString() ?? _nombreController.text;
              _apellidoController.text = freshUser['apellido']?.toString() ?? _apellidoController.text;
              _correoController.text = freshUser['correo']?.toString() ?? _correoController.text;
              _telefonoController.text = freshUser['telefono']?.toString() ?? _telefonoController.text;
              _documentoController.text = freshUser['documento']?.toString() ?? _documentoController.text;
              final apiTipoDoc = freshUser['tipoDocumento']?.toString().toUpperCase();
              if (apiTipoDoc != null && _tiposDocumento.any((t) => t['value'] == apiTipoDoc)) {
                _tipoDocumento = apiTipoDoc;
              }
            }
          } catch (_) {
            // Continúa con datos de sesión si falla la red
          }

          // Cargar datos según rol
          if (_rol == 'CONDUCTOR') {
            try {
              final conductor = await ConductorService.obtenerPorUsuario(_usuarioId!);
              _conductorId = conductor['_id']?.toString() ?? conductor['id']?.toString();
              final condFoto = conductor['fotoPerfil']?.toString() ?? '';
              if (condFoto.isNotEmpty) {
                _fotoPerfil = condFoto;
              }
            } catch (_) {}
          }

          if (_rol == 'CLIENTE') {
            try {
              final cliente = await ClienteService.obtenerClienteActual();
              if (mounted && cliente != null) {
                _clienteId = cliente['_id']?.toString() ?? cliente['id']?.toString();
                _direccionController.text = cliente['direccion']?.toString() ?? '';
              }
            } catch (_) {}
          }
        }
      }

      _correoOriginal = _correoController.text.trim().toLowerCase();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onCorreoChanged() {
    final correo = _correoController.text.trim().toLowerCase();
    _correoDebounce?.cancel();

    if (_isLoading || correo == _correoOriginal || AuthValidators.validateCorreo(correo) != null) {
      if (_correoDupError != null || _correoVerificando) {
        setState(() {
          _correoDupError = null;
          _correoVerificando = false;
        });
      }
      return;
    }

    setState(() {
      _correoVerificando = true;
      _correoDupError = null;
    });

    _correoDebounce = Timer(const Duration(milliseconds: 500), () async {
      final error = await _verificarCorreoDisponible(correo);
      // Si el usuario siguió escribiendo, esta respuesta ya no aplica
      if (!mounted || _correoController.text.trim().toLowerCase() != correo) return;
      setState(() {
        _correoDupError = error;
        _correoVerificando = false;
      });
    });
  }

  /// Devuelve el mensaje de error si el correo ya pertenece a otro usuario, o null si está libre.
  Future<String?> _verificarCorreoDisponible(String correo) async {
    try {
      final res = await AuthService.checkEmail(correo);
      return res['exists'] == true ? 'Este correo electrónico ya está registrado en otro usuario.' : null;
    } catch (e) {
      // Error de red: no se bloquea aquí; el backend vuelve a validar al guardar
      debugPrint('Error verificando correo: $e');
      return null;
    }
  }

  Future<void> _guardarPerfil() async {
    if (_isSaving) return;

    if (_correoVerificando) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Espera a que finalice la verificación del correo.'),
          backgroundColor: Color(0xFFFB9833),
        ),
      );
      return;
    }

    setState(() {
      _submittedOnce = true;
      _touched.addAll([
        'nombre',
        'apellido',
        'correo',
        'telefono',
        'direccion',
        'passwordActual',
        'nuevaPassword',
        'confirmarPassword',
      ]);
    });

    final formValid = _formKey.currentState!.validate();

    if (_cambiarPassword) {
      final currentErr = AuthValidators.validateCurrentPassword(
        _passwordActualController.text,
      );
      final newErr = AuthValidators.validateNewPassword(
        _nuevaPasswordController.text,
      );
      final confirmErr = AuthValidators.validateConfirmPassword(
        _confirmarPasswordController.text,
        _nuevaPasswordController.text,
      );

      setState(() {
        _passwordActualError = currentErr;
        _nuevaPasswordError = newErr;
        _confirmarPasswordError = confirmErr;
      });

      if (!formValid ||
          currentErr != null ||
          newErr != null ||
          confirmErr != null) {
        final firstPasswordError =
            currentErr ?? newErr ?? confirmErr ?? 'Por favor revisa los campos señalados.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(firstPasswordError),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    } else if (!formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor revisa los campos señalados.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: No se encontró la sesión del usuario.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final correoNuevo = _correoController.text.trim().toLowerCase();
    if (correoNuevo != _correoOriginal) {
      final dupError = await _verificarCorreoDisponible(correoNuevo);
      if (!mounted) return;
      if (dupError != null) {
        setState(() {
          _correoDupError = dupError;
          _isSaving = false;
        });
        _formKey.currentState?.validate();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(dupError), backgroundColor: Colors.redAccent),
        );
        return;
      }
    }

    try {
      // 1. Si se solicitó cambio de contraseña, verificar y actualizar primero en el backend autenticado
      if (_cambiarPassword) {
        await AuthService.changePassword(
          currentPassword: _passwordActualController.text,
          newPassword: _nuevaPasswordController.text,
          confirmPassword: _confirmarPasswordController.text,
        );
      }

      // 2. Actualizar usuario principal (sin enviar password sin verificar)
      final datosUsuario = {
        'nombre': _nombreController.text.trim(),
        'apellido': _apellidoController.text.trim(),
        'tipoDocumento': _tipoDocumento,
        'documento': _documentoController.text.trim(),
        'correo': _correoController.text.trim().toLowerCase(),
        'telefono': _telefonoController.text.trim(),
      };

      await UsuarioService.actualizar(_usuarioId!, datosUsuario);

      // 3. Si es Cliente, actualizar dirección en Cliente
      if (_esCliente && _clienteId != null) {
        await ClienteService.update(_clienteId!, {
          'direccion': _direccionController.text.trim(),
        });
      }
      _correoOriginal = correoNuevo;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _cambiarPassword
                      ? 'Contraseña y perfil actualizados correctamente.'
                      : 'Perfil actualizado correctamente.',
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF12566B),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pop(true);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _passwordActualError =
            e.fieldErrors['currentPassword'] ?? _passwordActualError;
        _nuevaPasswordError =
            e.fieldErrors['newPassword'] ?? _nuevaPasswordError;
        _confirmarPasswordError =
            e.fieldErrors['confirmPassword'] ?? _confirmarPasswordError;
        if (e.message.toLowerCase().contains('contraseña actual')) {
          _passwordActualError = e.message;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);

      String errorMsg = e.toString().replaceAll('Exception:', '').trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg.isEmpty ? 'Error al actualizar el perfil.' : errorMsg),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _cambiarFotoPerfil() async {
    try {
      final picker = ImagePicker();
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Seleccionar foto de perfil',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded, color: AppColors.petrolBase),
                  title: const Text('Tomar foto con la cámara'),
                  onTap: () => Navigator.pop(ctx, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded, color: AppColors.petrolBase),
                  title: const Text('Elegir de la galería'),
                  onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                ),
              ],
            ),
          ),
        ),
      );

      if (source == null) return;

      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );

      if (pickedFile == null) return;

      setState(() => _isUploadingPhoto = true);

      // 1. Subir imagen a Cloudinary en folder perfiles
      final photoUrl = await CloudinaryService.subirImagen(
        pickedFile,
        folder: 'perfiles',
      );

      // 2. Si es conductor, actualizar en Conductor
      if (_rol == 'CONDUCTOR' && _conductorId != null) {
        try {
          await ConductorService.actualizar(_conductorId!, {
            'fotoPerfil': photoUrl,
          });
        } catch (_) {}
      }

      // 3. Actualizar foto en la sesión local
      final sessionUser = await AuthService.obtenerUsuario();
      if (sessionUser != null) {
        sessionUser['fotoPerfil'] = photoUrl;
        sessionUser['foto'] = photoUrl;
        await AuthService.guardarUsuario(sessionUser);
      }

      if (!mounted) return;

      setState(() {
        _fotoPerfil = photoUrl;
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto de perfil actualizada correctamente.'),
          backgroundColor: AppColors.petrolBase,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al subir la foto: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = (_nombreController.text.isNotEmpty ? _nombreController.text[0] : '') +
        (_apellidoController.text.isNotEmpty ? _apellidoController.text[0] : '');

    final bool esConductor = _rol == 'CONDUCTOR' || _rol == 'CONDUCTORES';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: buildMcFormAppBar(
        context,
        title: 'Editar Perfil',
        subtitle: 'Mantén tus datos y seguridad actualizados',
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: McColors.accent),
            )
          : SafeArea(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card con Avatar
                      _buildHeaderCard(initials),

                      const SizedBox(height: 24),

                      // Sección: Datos Personales
                      _buildSectionCard(
                        title: 'Datos Personales',
                        icon: Icons.person_rounded,
                        children: [
                          _buildTextField(
                            fieldKey: 'nombre',
                            controller: _nombreController,
                            focusNode: _nombreFocus,
                            label: 'Nombre',
                            hint: 'Ingresa tu nombre',
                            icon: Icons.badge_outlined,
                            readOnly: esConductor,
                            textCapitalization: TextCapitalization.words,
                            validator: (val) {
                              if (_esCliente) return AuthValidators.validateNombre(val);
                              if (val == null || val.trim().isEmpty) {
                                return 'El nombre es obligatorio.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            fieldKey: 'apellido',
                            controller: _apellidoController,
                            focusNode: _apellidoFocus,
                            label: 'Apellido',
                            hint: 'Ingresa tu apellido',
                            icon: Icons.badge_outlined,
                            readOnly: esConductor,
                            textCapitalization: TextCapitalization.words,
                            validator: (val) {
                              if (_esCliente) return AuthValidators.validateApellido(val);
                              if (val == null || val.trim().isEmpty) {
                                return 'El apellido es obligatorio.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildDropdownTipoDocumento(enabled: false),
                          const SizedBox(height: 16),
                          _buildTextField(
                            fieldKey: 'documento',
                            controller: _documentoController,
                            label: 'Número de Documento',
                            hint: 'Ej. 1020304050',
                            icon: Icons.pin_outlined,
                            keyboardType: TextInputType.text,
                            readOnly: true,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sección: Contacto
                      _buildSectionCard(
                        title: 'Datos de Contacto',
                        icon: Icons.contact_mail_rounded,
                        children: [
                          _buildTextField(
                            fieldKey: 'correo',
                            controller: _correoController,
                            focusNode: _correoFocus,
                            label: 'Correo Electrónico',
                            hint: 'ejemplo@correo.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            readOnly: esConductor,
                            validator: (val) => AuthValidators.validateCorreo(val) ?? _correoDupError,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            fieldKey: 'telefono',
                            controller: _telefonoController,
                            focusNode: _telefonoFocus,
                            label: 'Número de Teléfono',
                            hint: 'Ej. 3001234567',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: (val) {
                              if (_esCliente) return AuthValidators.validateTelefono(val);
                              if (val == null || val.trim().isEmpty) {
                                return 'El teléfono es obligatorio.';
                              }
                              if (val.trim().length < 7) {
                                return 'Debe tener al menos 7 dígitos.';
                              }
                              return null;
                            },
                          ),
                          if (_esCliente) ...[
                            const SizedBox(height: 16),
                            _buildTextField(
                              fieldKey: 'direccion',
                              controller: _direccionController,
                              focusNode: _direccionFocus,
                              label: 'Dirección de Residencia',
                              hint: 'Ej. Calle 45 # 12-34',
                              icon: Icons.home_outlined,
                              textCapitalization: TextCapitalization.sentences,
                              validator: AuthValidators.validateDireccion,
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Sección: Cambiar Contraseña (Opcional)
                      _buildSecurityCard(),

                      const SizedBox(height: 32),

                      // Botón Guardar Cambios estilo píldora landing
                      McPillButton(
                        label: _isSaving ? 'Guardando...' : 'Guardar Cambios',
                        icon: Icons.check_rounded,
                        isLoading: _isSaving,
                        onTap: _isSaving ? null : _guardarPerfil,
                      ),

                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderCard(String initials) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: McColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: McColors.heroShadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -34,
              child: Container(
                width: 140,
                height: 140,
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
                  McPressable(
                    onTap: _isUploadingPhoto ? null : _cambiarFotoPerfil,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [McColors.accent, McColors.petrolLight],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: McColors.bgDeep,
                              shape: BoxShape.circle,
                            ),
                            child: _isUploadingPhoto
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: McColors.accent,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : (_fotoPerfil != null &&
                                        _fotoPerfil!.isNotEmpty)
                                    ? ClipOval(
                                        child: Image.network(
                                          _fotoPerfil!,
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Center(
                                            child: initials.isNotEmpty
                                                ? Text(
                                                    initials.toUpperCase(),
                                                    style: const TextStyle(
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.person,
                                                    color: Colors.white,
                                                    size: 38,
                                                  ),
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: initials.isNotEmpty
                                            ? Text(
                                                initials.toUpperCase(),
                                                style: const TextStyle(
                                                  fontSize: 25,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.person,
                                                color: Colors.white,
                                                size: 38,
                                              ),
                                      ),
                          ),
                        ),
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: McColors.accent,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: McColors.bgDeep, width: 2.2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 13,
                              color: McColors.bgDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_nombreController.text} ${_apellidoController.text}'
                                  .trim()
                                  .isEmpty
                              ? 'Mi Perfil'
                              : '${_nombreController.text} ${_apellidoController.text}'
                                  .trim(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _correoController.text.isEmpty
                              ? 'Modifica tus datos de perfil'
                              : _correoController.text,
                          style: TextStyle(
                            fontSize: 12.8,
                            color: Colors.white.withValues(alpha: 0.74),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: McColors.accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: McColors.accent.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            _rol.isEmpty ? 'USUARIO' : _rol,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: McColors.accent,
                            ),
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
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: McColors.border),
        boxShadow: McColors.softCardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          McFormSectionHeader(title: title, icon: icon),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String fieldKey,
    required TextEditingController controller,
    FocusNode? focusNode,
    required String label,
    required String hint,
    required IconData icon,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    final showErr =
        !readOnly && (_submittedOnce || _touched.contains(fieldKey));
    final hasError =
        showErr && validator != null && validator(controller.text) != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: hasError ? McColors.danger : McColors.petrolBase,
              ),
            ),
            if (readOnly)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: McColors.petrolTint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: McColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 11, color: McColors.textSecondary),
                    SizedBox(width: 3),
                    Text(
                      'No editable',
                      style: TextStyle(
                        fontSize: 10,
                        color: McColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          autovalidateMode: showErr
              ? AutovalidateMode.always
              : AutovalidateMode.onUserInteraction,
          onChanged: readOnly
              ? null
              : (_) {
                  setState(() {
                    _touched.add(fieldKey);
                  });
                },
          style: TextStyle(
            fontSize: 14.5,
            color: readOnly ? McColors.textSecondary : McColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          decoration: mcFormInputDecoration(
            hintText: hint,
            prefixIcon: icon,
            iconColor: McColors.petrolBase,
            readOnly: readOnly,
            isError: hasError,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownTipoDocumento({bool enabled = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'TIPO DE DOCUMENTO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: McColors.petrolBase,
              ),
            ),
            if (!enabled)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: McColors.petrolTint,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: McColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 11, color: McColors.textSecondary),
                    SizedBox(width: 3),
                    Text(
                      'No editable',
                      style: TextStyle(
                        fontSize: 10,
                        color: McColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _tiposDocumento.any((t) => t['value'] == _tipoDocumento)
              ? _tipoDocumento
              : 'CC',
          style: TextStyle(
            fontSize: 14.5,
            color: enabled ? McColors.textPrimary : McColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
          decoration: mcFormInputDecoration(
            prefixIcon: Icons.assignment_ind_outlined,
            iconColor: McColors.petrolBase,
            readOnly: !enabled,
          ),
          items: _tiposDocumento.map((tipo) {
            return DropdownMenuItem<String>(
              value: tipo['value'],
              child: Text(
                tipo['label']!,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: enabled
              ? (val) {
                  if (val != null) {
                    setState(() => _tipoDocumento = val);
                  }
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderGray),
        boxShadow: [
          BoxShadow(
            color: AppColors.petrolDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.petrolPale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lock_outline_rounded, color: AppColors.petrolBase, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Cambio de Contraseña',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: _cambiarPassword,
                activeThumbColor: AppColors.accentOrange,
                onChanged: (val) {
                  setState(() {
                    _cambiarPassword = val;
                    if (!val) {
                      _passwordActualController.clear();
                      _nuevaPasswordController.clear();
                      _confirmarPasswordController.clear();
                      _passwordActualError = null;
                      _nuevaPasswordError = null;
                      _confirmarPasswordError = null;
                    }
                  });
                },
              ),
            ],
          ),
          if (_cambiarPassword) ...[
            const SizedBox(height: 16),
            const Text(
              'Ingresa tu contraseña actual y tu nueva contraseña para actualizarla:',
              style: TextStyle(fontSize: 13, color: AppColors.slateGray),
            ),
            const SizedBox(height: 14),
            _buildPasswordField(
              controller: _passwordActualController,
              focusNode: _passwordActualFocus,
              label: 'Contraseña Actual',
              hint: 'Ingresa tu contraseña actual',
              obscureText: _obscurePasswordActual,
              errorText: _passwordActualError,
              onToggleVisibility: () {
                setState(() => _obscurePasswordActual = !_obscurePasswordActual);
              },
              onChanged: (val) {
                setState(() {
                  _touched.add('passwordActual');
                  _passwordActualError =
                      AuthValidators.validateCurrentPassword(val);
                });
              },
            ),
            const SizedBox(height: 14),
            _buildPasswordField(
              controller: _nuevaPasswordController,
              focusNode: _nuevaPasswordFocus,
              label: 'Nueva Contraseña',
              hint: 'Mínimo 6 caracteres',
              obscureText: _obscureNuevaPassword,
              errorText: _nuevaPasswordError,
              onToggleVisibility: () {
                setState(() => _obscureNuevaPassword = !_obscureNuevaPassword);
              },
              onChanged: (val) {
                setState(() {
                  _touched.add('nuevaPassword');
                  _nuevaPasswordError = AuthValidators.validateNewPassword(val);
                  if (_touched.contains('confirmarPassword') ||
                      _confirmarPasswordController.text.isNotEmpty) {
                    _confirmarPasswordError =
                        AuthValidators.validateConfirmPassword(
                      _confirmarPasswordController.text,
                      val,
                    );
                  }
                });
              },
            ),
            const SizedBox(height: 14),
            _buildPasswordField(
              controller: _confirmarPasswordController,
              focusNode: _confirmarPasswordFocus,
              label: 'Confirmar Nueva Contraseña',
              hint: 'Repite la contraseña',
              obscureText: _obscureConfirmarPassword,
              errorText: _confirmarPasswordError,
              onToggleVisibility: () {
                setState(() => _obscureConfirmarPassword = !_obscureConfirmarPassword);
              },
              onChanged: (val) {
                setState(() {
                  _touched.add('confirmarPassword');
                  _confirmarPasswordError =
                      AuthValidators.validateConfirmPassword(
                    val,
                    _nuevaPasswordController.text,
                  );
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    FocusNode? focusNode,
    required String label,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: hasError ? McColors.danger : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9EACB2), fontSize: 14),
            errorText: errorText,
            prefixIcon: Icon(
              Icons.lock_outline,
              color: hasError ? McColors.danger : AppColors.slateGray,
              size: 20,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: hasError ? McColors.danger : AppColors.slateGray,
                size: 20,
              ),
              onPressed: onToggleVisibility,
            ),
            filled: true,
            fillColor: hasError ? const Color(0xFFFFF5F6) : const Color(0xFFF7FAFA),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: hasError ? McColors.danger : AppColors.borderGray,
                width: hasError ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: hasError ? McColors.danger : AppColors.petrolBase,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: McColors.danger, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: McColors.danger, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
