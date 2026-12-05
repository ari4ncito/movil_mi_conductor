import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/cliente_service.dart';
import '../../theme/mc_theme.dart';
import '../../widgets/mc_ui.dart';
import '../client/services/request_ride_screen.dart';
import '../client/vehicles/my_vehicles_screen.dart';
import '../shared/notifications_screen.dart';
import 'client_history_screen.dart';
import 'client_profile_screen.dart';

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
  static const Color accentOrangeSoft = McColors.accentSoft;
  static const Color white = Colors.white;
}

class ClientSection extends StatefulWidget {
  final bool isGuest;

  const ClientSection({super.key, required this.isGuest});

  @override
  State<ClientSection> createState() => _ClientSectionState();
}

class _ClientSectionState extends State<ClientSection>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  Timer? _sessionMonitorTimer;
  String _nombreCliente = '';
  String _fotoPerfil = '';

  String get _initials {
    final n = _nombreCliente.trim();
    if (n.isNotEmpty) {
      final parts = n.split(' ');
      if (parts.length >= 2 && parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return n.substring(0, n.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'C';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cargarDatosCliente();
    if (!widget.isGuest) {
      ClienteService.verificarEstadoCuentaActiva();
      _sessionMonitorTimer = Timer.periodic(
        const Duration(seconds: 6),
        (_) => ClienteService.verificarEstadoCuentaActiva(),
      );
    }
  }

  Future<void> _cargarDatosCliente() async {
    try {
      final user = await AuthService.obtenerUsuario();
      if (user != null && mounted) {
        final nombre = user['nombre']?.toString() ?? '';
        final apellido = user['apellido']?.toString() ?? '';
        String foto = user['fotoPerfil']?.toString() ?? user['foto']?.toString() ?? '';
        try {
          final cliente = await ClienteService.obtenerClienteActual();
          if (cliente != null) {
            final cFoto = cliente['foto']?.toString() ?? '';
            if (cFoto.isNotEmpty) foto = cFoto;
          }
        } catch (_) {}

        if (!mounted) return;
        setState(() {
          _nombreCliente = '$nombre $apellido'.trim().isNotEmpty ? '$nombre $apellido'.trim() : nombre;
          _fotoPerfil = foto;
        });
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !widget.isGuest) {
      ClienteService.verificarEstadoCuentaActiva();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sessionMonitorTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  final List<Widget> _screens = [
    const RequestRideScreen(),
    const MyVehiclesScreen(),
    const ClientHistoryScreen(),
    const ClientProfileScreen(),
  ];

  final List<_NavItemData> _navItems = const [
    _NavItemData(
      label: 'Inicio',
      filledIcon: Icons.home_rounded,
      outlineIcon: Icons.home_outlined,
    ),
    _NavItemData(
      label: 'Vehículos',
      filledIcon: Icons.directions_car_filled_rounded,
      outlineIcon: Icons.directions_car_outlined,
    ),
    _NavItemData(
      label: 'Actividad',
      filledIcon: Icons.history_rounded,
      outlineIcon: Icons.history_outlined,
    ),
    _NavItemData(
      label: 'Perfil',
      filledIcon: Icons.person_rounded,
      outlineIcon: Icons.person_outline_rounded,
    ),
  ];

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: _buildAppBar(),
      body: SafeArea(
        top: false,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: _screens,
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 72,
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: McColors.heroGradient,
              ),
            ),
            Positioned(
              right: -30,
              top: -35,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      McColors.accent.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ],
        ),
      ),
      title: Row(
        children: [
          McPressable(
            onTap: widget.isGuest ? null : () => _onNavTap(3),
            child: Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [McColors.accent, McColors.petrolLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: McColors.accent.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: McColors.bgDeep,
                ),
                child: widget.isGuest
                    ? const McBrandLogo(size: 40, showGlow: false)
                    : (_fotoPerfil.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              _fotoPerfil,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                child: Text(
                                  _initials,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              _initials,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          )),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.isGuest
                      ? 'Mi Conductor.'
                      : (_nombreCliente.isNotEmpty
                          ? 'Hola, ${_nombreCliente.split(' ').first}'
                          : 'Mi Conductor.'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                    letterSpacing: 0.1,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    McPulseDot(
                      color: widget.isGuest
                          ? McColors.accent
                          : McColors.success,
                      size: 6,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        widget.isGuest
                            ? 'Modo Invitado'
                            : 'Servicio disponible 24/7',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.isGuest)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: McColors.accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: McColors.accent.withValues(alpha: 0.55),
                  width: 1,
                ),
              ),
              child: const Text(
                'Invitado',
                style: TextStyle(
                  color: McColors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
        ],
      ),
      actions: [
        if (!widget.isGuest)
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: McPressable(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 4, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: McColors.bgDeep,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.09),
            ),
            boxShadow: [
              BoxShadow(
                color: McColors.bgDeep.withValues(alpha: 0.28),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_navItems.length, (index) {
              final item = _navItems[index];
              final selected = _currentIndex == index;
              return Expanded(
                child: _NavButton(
                  selected: selected,
                  item: item,
                  onTap: () => _onNavTap(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final IconData filledIcon;
  final IconData outlineIcon;

  const _NavItemData({
    required this.label,
    required this.filledIcon,
    required this.outlineIcon,
  });
}

class _NavButton extends StatelessWidget {
  final bool selected;
  final _NavItemData item;
  final VoidCallback onTap;

  const _NavButton({
    required this.selected,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return McPressable(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: selected
              ? McColors.accent.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? McColors.accent.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected ? McColors.accent : Colors.transparent,
                shape: BoxShape.circle,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: McColors.accent.withValues(alpha: 0.42),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : const [],
              ),
              child: Icon(
                selected ? item.filledIcon : item.outlineIcon,
                color: selected
                    ? McColors.bgDeep
                    : Colors.white.withValues(alpha: 0.65),
                size: 20,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
