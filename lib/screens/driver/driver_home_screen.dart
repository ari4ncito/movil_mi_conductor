import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/solicitud.dart';
import '../../services/auth_service.dart';
import '../../services/conductor_service.dart';
import '../../services/solicitud_service.dart';
import '../../theme/mc_theme.dart';
import '../../widgets/mc_ui.dart';
import 'services_driver/driver_arrived_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool _isLoading = true;
  bool _isUpdatingAvailability = false;
  bool _isAvailable = false;

  // ignore: unused_field
  String? _conductorId;
  // ignore: unused_field
  Map<String, dynamic>? _conductor;

  String? _error;

  Timer? _pollingTimer;
  Solicitud? _solicitudAsignada;
  final SolicitudService _solicitudService = SolicitudService();

  @override
  void initState() {
    super.initState();
    _cargarConductor();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _refrescarSolicitud() async {
    if (!mounted || _conductorId == null) return;
    try {
      final solicitudes = await _solicitudService.listar();
      final activa = solicitudes.where((s) {
        final estadoUpper = (s.estado ?? '').trim().toUpperCase();
        final isTerminated = [
          'COMPLETADO',
          'COMPLETADA',
          'FINALIZADO',
          'FINALIZADA',
          'CANCELADO',
          'CANCELADA',
        ].contains(estadoUpper);
        final matchesConductor = s.conductorId == _conductorId;
        return !isTerminated && matchesConductor;
      }).toList();

      if (mounted) {
        setState(() {
          _solicitudAsignada = activa.isNotEmpty ? activa.first : null;
        });
      }
    } catch (e) {
      debugPrint('Error al refrescar solicitud: $e');
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _refrescarSolicitud();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      if (!_isAvailable || _conductorId == null) return;
      await _refrescarSolicitud();
    });
  }

  Future<void> _cargarConductor() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final usuario = await AuthService.obtenerUsuario();

      if (usuario == null) {
        throw Exception('No hay una sesión activa.');
      }

      final usuarioId = usuario['_id'] ?? usuario['id'];

      if (usuarioId == null) {
        throw Exception('No se encontró el ID del usuario.');
      }

      final conductor = await ConductorService.obtenerPorUsuario(
        usuarioId.toString(),
      );

      if (!mounted) return;

      setState(() {
        _conductor = conductor;
        _conductorId =
            conductor['_id']?.toString() ?? conductor['id']?.toString();
        _isAvailable = conductor['disponible'] == true;
        _isLoading = false;
      });

      if (_isAvailable) {
        _startPolling();
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _cambiarDisponibilidad(bool value) async {
    if (_conductorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontró el conductor.')),
      );
      return;
    }

    if (_isUpdatingAvailability) return;

    final disponibilidadAnterior = _isAvailable;

    setState(() {
      _isAvailable = value;
      _isUpdatingAvailability = true;
    });

    try {
      final conductor = await ConductorService.actualizarDisponibilidad(
        _conductorId!,
        value,
      );

      if (!mounted) return;

      setState(() {
        _conductor = conductor;
        _isAvailable = conductor['disponible'] == true;
        _isUpdatingAvailability = false;
      });

      if (_isAvailable) {
        _startPolling();
      } else {
        _pollingTimer?.cancel();
        _solicitudAsignada = null;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor:
              _isAvailable ? McColors.bgDeep : McColors.textSecondary,
          content: Text(
            _isAvailable
                ? 'Ahora estás disponible para recibir solicitudes.'
                : 'Ahora estás fuera de servicio.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isAvailable = disponibilidadAnterior;
        _isUpdatingAvailability = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: McColors.danger,
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: McColors.background,
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(
              color: McColors.accent,
            ),
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: McColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: McColors.border),
                  boxShadow: McColors.softCardShadow(),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: McColors.dangerSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: McColors.danger,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No se pudo cargar el conductor',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: McColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: McColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    McPillButton(
                      label: 'Reintentar',
                      icon: Icons.refresh_rounded,
                      onTap: _cargarConductor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: McColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: McColors.accent,
          backgroundColor: McColors.bgDeep,
          onRefresh: _cargarConductor,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    McAnimatedEntrance(child: _buildAvailabilityHero()),
                    const SizedBox(height: 18),
                    McAnimatedEntrance(
                      delay: const Duration(milliseconds: 90),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isAvailable
                            ? (_solicitudAsignada == null
                                ? _buildWaitingRadarCard()
                                : _buildAssignedTripCard())
                            : _buildOfflineCard(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    McAnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: _buildQuickStandardsCard(),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailabilityHero() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: _isAvailable
            ? McColors.heroGradient
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1F313A), Color(0xFF122129)],
              ),
        border: Border.all(
          color: _isAvailable
              ? McColors.accent.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.08),
        ),
        boxShadow: McColors.heroShadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            if (_isAvailable)
              Positioned(
                right: -36,
                top: -36,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        McColors.accent.withValues(alpha: 0.28),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _isAvailable
                              ? McColors.success.withValues(alpha: 0.16)
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _isAvailable
                                ? McColors.success.withValues(alpha: 0.45)
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isAvailable)
                              const McPulseDot(
                                color: Color(0xFF34D399),
                                size: 6.5,
                              )
                            else
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                            const SizedBox(width: 7),
                            Text(
                              _isAvailable ? 'EN SERVICIO' : 'FUERA DE SERVICIO',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.3,
                                color: _isAvailable
                                    ? const Color(0xFF34D399)
                                    : Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isAvailable,
                        onChanged: _isUpdatingAvailability
                            ? null
                            : _cambiarDisponibilidad,
                        activeThumbColor: McColors.bgDeep,
                        activeTrackColor: McColors.accent,
                        inactiveThumbColor: Colors.white70,
                        inactiveTrackColor: Colors.white.withValues(alpha: 0.18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isAvailable
                        ? 'Listo para recibir solicitudes'
                        : 'Activa tu disponibilidad',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _isAvailable
                        ? 'Tu ubicación y estado están sincronizados en tiempo real con la central.'
                        : 'Enciende el interruptor superior cuando estés listo para conducir.',
                    style: TextStyle(
                      fontSize: 12.8,
                      color: Colors.white.withValues(alpha: 0.74),
                      height: 1.4,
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

  Widget _buildWaitingRadarCard() {
    return Container(
      key: const ValueKey('waiting'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: McColors.border),
        boxShadow: McColors.softCardShadow(),
      ),
      child: Column(
        children: [
          const McAnimatedRadar(
            icon: Icons.radar_rounded,
            color: McColors.accent,
            size: 112,
          ),
          const SizedBox(height: 18),
          const McEyebrow(text: 'Búsqueda activa'),
          const SizedBox(height: 6),
          const Text(
            'Esperando viaje...',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: McColors.bgDeep,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Cuando se te asigne una nueva solicitud aparecerá aquí automáticamente. También puedes deslizar hacia abajo para actualizar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.2,
              color: McColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedTripCard() {
    final solicitud = _solicitudAsignada!;
    return Container(
      key: const ValueKey('assigned'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: McColors.accent.withValues(alpha: 0.55),
          width: 1.4,
        ),
        boxShadow: McColors.softCardShadow(opacity: 0.09),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: McColors.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: McColors.accentShadow(),
                ),
                child: const Icon(
                  Icons.local_taxi_rounded,
                  color: McColors.bgDeep,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡Servicio Asignado!',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: McColors.bgDeep,
                      ),
                    ),
                    if (solicitud.codigo != null)
                      Text(
                        solicitud.codigo!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: McColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: McColors.successSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const McPulseDot(color: McColors.success, size: 5.5),
                    const SizedBox(width: 5),
                    Text(
                      (solicitud.estado ?? 'EN PROCESO')
                          .replaceAll('_', ' ')
                          .toUpperCase(),
                      style: const TextStyle(
                        color: McColors.successDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 10.5,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: McColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: McColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    gradient: McColors.heroGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: McColors.accent,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PASAJERO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: McColors.textSecondary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        solicitud.clienteNombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: McColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: McColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: McColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const Icon(
                      Icons.radio_button_checked,
                      color: McColors.success,
                      size: 18,
                    ),
                    Container(
                      width: 2,
                      height: 34,
                      color: McColors.border,
                    ),
                    const Icon(
                      Icons.location_on_rounded,
                      color: McColors.accent,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PUNTO DE RECOGIDA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: McColors.textSecondary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        solicitud.origen ?? 'Origen desconocido',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: McColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'DESTINO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: McColors.textSecondary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        solicitud.destino ?? 'Destino desconocido',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: McColors.bgDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          McPillButton(
            label: 'Ver Viaje',
            icon: Icons.navigation_rounded,
            onTap: () async {
              if (_solicitudAsignada != null) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DriverArrivedScreen(
                      solicitud: _solicitudAsignada,
                    ),
                  ),
                );
                await _refrescarSolicitud();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineCard() {
    return Container(
      key: const ValueKey('offline'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: McColors.border),
        boxShadow: McColors.softCardShadow(),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              color: McColors.petrolPale,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.pause_circle_outline_rounded,
              color: McColors.petrolBase,
              size: 42,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Estás fuera de servicio',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: McColors.bgDeep,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Activa tu disponibilidad para conectarte y recibir solicitudes de conducción en tu zona.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.3,
              color: McColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          McPillButton(
            label: 'Conectarme ahora',
            icon: Icons.power_settings_new_rounded,
            isLoading: _isUpdatingAvailability,
            onTap: _isUpdatingAvailability
                ? null
                : () => _cambiarDisponibilidad(true),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStandardsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: McColors.border),
        boxShadow: McColors.softCardShadow(opacity: 0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const McEyebrow(
            text: 'Estándar Mi Conductor',
            color: McColors.petrolBase,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _standardTile(
                  Icons.photo_camera_outlined,
                  'Inspección',
                  'Registra fotos al recibir y entregar',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _standardTile(
                  Icons.shield_outlined,
                  'Seguridad',
                  'Verifica identidad y código de inicio',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _standardTile(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: McColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: McColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: McColors.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: McColors.accentDeep, size: 18),
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: McColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: McColors.textSecondary,
              height: 1.32,
            ),
          ),
        ],
      ),
    );
  }
}
