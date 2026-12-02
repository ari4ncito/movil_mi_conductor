import 'package:flutter/material.dart';

import 'driver_home_screen.dart';
import 'driver_history_screen.dart';
import '../client/client_section.dart';
import '../auth/login_screen.dart';
import '../shared/edit_profile_screen.dart';
import '../shared/help_support_screen.dart';
import '../shared/settings_screen.dart';
import '../shared/notifications_screen.dart';

import '../../services/auth_service.dart';
import '../../services/conductor_service.dart';

// ─────────────────────────────────────────────
// Paleta de la app: azul petróleo, escalas de azul oscuro,
// grises y un acento en naranja.
// ─────────────────────────────────────────────
class AppColors {
  static const Color background = Color(0xFFF2F5F6);
  static const Color petrolDark = Color(0xFF0B3B4A);
  static const Color petrolBase = Color(0xFF12566B);
  static const Color petrolLight = Color(0xFF1D7A94);
  static const Color petrolPale = Color(0xFFE7F0F2);
  static const Color slateGray = Color(0xFF5C6B73);
  static const Color borderGray = Color(0xFFE1E7E9);
  static const Color textPrimary = Color(0xFF16262D);
  static const Color accentOrange = Color(0xFFE8821E);
  static const Color accentOrangeSoft = Color(0xFFFBE3CB);
  static const Color white = Colors.white;
}

class DriverSection extends StatefulWidget {
  const DriverSection({super.key});

  @override
  State<DriverSection> createState() => _DriverSectionState();
}

class _DriverSectionState extends State<DriverSection> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  String _nombreConductor = '';
  String _apellidoConductor = '';
  String _fotoPerfil = '';

  String get _initials {
    final n = _nombreConductor.trim();
    final a = _apellidoConductor.trim();
    if (n.isNotEmpty && a.isNotEmpty) {
      return '${n[0]}${a[0]}'.toUpperCase();
    }
    if (n.isNotEmpty) {
      return n.substring(0, n.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'C';
  }

  @override
  void initState() {
    super.initState();
    _cargarNombreConductor();
  }

  Future<void> _cargarNombreConductor() async {
    try {
      final user = await AuthService.obtenerUsuario();
      if (user != null && mounted) {
        final nombre = user['nombre']?.toString() ?? '';
        final apellido = user['apellido']?.toString() ?? '';
        String foto = user['fotoPerfil']?.toString() ?? user['foto']?.toString() ?? '';
        final usuarioId = user['_id'] ?? user['id'];
        if (usuarioId != null) {
          try {
            final conductor = await ConductorService.obtenerPorUsuario(usuarioId.toString());
            final condFoto = conductor['fotoPerfil']?.toString() ?? '';
            if (condFoto.isNotEmpty) {
              foto = condFoto;
            }
          } catch (_) {}
        }
        if (!mounted) return;
        setState(() {
          _nombreConductor = nombre;
          _apellidoConductor = apellido;
          _fotoPerfil = foto;
        });
      }
    } catch (_) {}
  }

  final List<Widget> _screens = [
    const DriverHomeScreen(),
    const DriverHistoryScreen(),
    const _DriverProfileScreen(),
  ];

  final List<_NavItemData> _navItems = const [
    _NavItemData(
      label: 'Inicio',
      filledIcon: Icons.home_rounded,
      outlineIcon: Icons.home_outlined,
    ),
    _NavItemData(
      label: 'Historial',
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
      toolbarHeight: 68,
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.petrolDark, AppColors.petrolBase],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x330B3B4A),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5A63), Color(0xFF0B3B4A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: _fotoPerfil.isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      _fotoPerfil,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Text(
                          _initials,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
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
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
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
                  _nombreConductor.isNotEmpty
                      ? 'Bienvenido, $_nombreConductor'
                      : 'Bienvenido Conductor',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    letterSpacing: 0.2,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '¡Listo para rodar!',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: AppColors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsScreen(),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      splashColor: AppColors.petrolLight.withOpacity(0.15),
      highlightColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.petrolPale : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.petrolLight, AppColors.petrolDark],
                      )
                    : null,
                color: selected ? null : Colors.transparent,
                shape: BoxShape.circle,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.petrolBase.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Icon(
                selected ? item.filledIcon : item.outlineIcon,
                color: selected ? AppColors.white : AppColors.slateGray,
                size: 21,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.petrolDark : AppColors.slateGray,
              ),
              child: Text(item.label),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              height: 3,
              width: selected ? 16 : 0,
              decoration: BoxDecoration(
                color: AppColors.accentOrange,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// PERFIL DEL CONDUCTOR
// =====================================================

class _DriverProfileScreen extends StatefulWidget {
  const _DriverProfileScreen();

  @override
  State<_DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<_DriverProfileScreen> {
  bool _loading = true;

  String _nombre = 'Conductor';
  String _apellido = '';
  String _correo = '';
  String _telefono = '';
  String _licencia = '';
  String _categoria = '';
  String _experiencia = '';
  String _fotoPerfil = '';
  Map<String, dynamic>? _conductorData;
  bool _convirtiendoACliente = false;

  String get _initials {
    final n = _nombre.trim();
    final a = _apellido.trim();
    if (n.isNotEmpty && a.isNotEmpty) {
      return '${n[0]}${a[0]}'.toUpperCase();
    }
    if (n.isNotEmpty) {
      return n.substring(0, n.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'C';
  }

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    try {
      final usuario = await AuthService.obtenerUsuario();

      if (!mounted) return;

      if (usuario != null) {
        final usuarioId = usuario['_id'] ?? usuario['id'];
        Map<String, dynamic>? conductor;
        
        if (usuarioId != null) {
          try {
            conductor = await ConductorService.obtenerPorUsuario(usuarioId.toString());
          } catch (e) {
            // Ignore if conductor fetch fails
          }
        }

        if (!mounted) return;

        setState(() {
          _nombre = usuario['nombre']?.toString() ?? 'Conductor';
          _apellido = usuario['apellido']?.toString() ?? '';
          _correo = usuario['correo']?.toString() ?? '';
          _telefono = usuario['telefono']?.toString() ?? '';
          
          if (conductor != null) {
            _conductorData = conductor;
            _licencia = conductor['licencia']?.toString() ?? '';
            _categoria = conductor['categoriaLicencia']?.toString() ?? conductor['categoria']?.toString() ?? '';
            _experiencia = conductor['experiencia']?.toString() ?? '0';
            final condFoto = conductor['fotoPerfil']?.toString() ?? '';
            if (condFoto.isNotEmpty) {
              _fotoPerfil = condFoto;
            }
          }
          if (_fotoPerfil.isEmpty) {
            _fotoPerfil = usuario['fotoPerfil']?.toString() ?? usuario['foto']?.toString() ?? '';
          }
          
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    }
  }

  String get _nombreCompleto {
    final nombreCompleto = '$_nombre $_apellido'.trim();
    return nombreCompleto.isEmpty ? 'Conductor' : nombreCompleto;
  }

  Future<void> _confirmarCambioACliente() async {
    final conductorId = _conductorData?['_id'] ?? _conductorData?['id'];
    if (conductorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el identificador del conductor.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.swap_horiz_rounded, color: AppColors.accentOrange, size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Convertirse en Cliente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Al cambiar tu cuenta a modo cliente, tu perfil de conductor quedará inactivo y pasarás a utilizar la aplicación como cliente con tus mismos datos.\n\n¿Deseas continuar?',
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.slateGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: AppColors.slateGray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentOrange,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Sí, cambiar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() {
      _convirtiendoACliente = true;
    });

    try {
      final res = await ConductorService.convertirACliente(conductorId.toString());

      // Guardar nueva sesión con rol CLIENTE y nuevo token
      await AuthService.guardarSesion(res);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Cuenta cambiada a cliente con éxito!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const ClientSection(isGuest: false),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _convirtiendoACliente = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F3D44).withOpacity(0.04),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.petrolBase,
                        ),
                      )
                    : Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1B5A63), Color(0xFF0B3B4A)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0F3D44).withOpacity(0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: _fotoPerfil.isNotEmpty
                                ? ClipOval(
                                    child: Image.network(
                                      _fotoPerfil,
                                      width: 88,
                                      height: 88,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Center(
                                        child: Text(
                                          _initials,
                                          style: const TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      _initials,
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 16),

                          Text(
                            _nombreCompleto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded, size: 14, color: Color(0xFF059669)),
                                SizedBox(width: 5),
                                Text(
                                  'Conductor Verificado',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                          ),


                        ],
                      ),
              ),

              const SizedBox(height: 20),

              if (!_loading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F3D44).withOpacity(0.04),
                        blurRadius: 18,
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
                            width: 3.5,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.accentOrange,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Datos del conductor',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => _mostrarLicencias(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.petrolBase.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.badge_rounded,
                                  color: AppColors.petrolBase,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mi Licencia',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Toca para ver detalles y fotos',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slateGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.petrolBase,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F3D44).withOpacity(0.04),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildProfileOption(
                      icon: Icons.edit_rounded,
                      label: 'Editar Perfil',
                      onTap: () async {
                        final updated = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                        if (updated == true) {
                          _cargarUsuario();
                        }
                      },
                    ),

                    const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF1F5F9)),

                    _buildProfileOption(
                      icon: Icons.help_outline_rounded,
                      label: 'Ayuda y Soporte',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const HelpSupportScreen(),
                          ),
                        );
                      },
                    ),

                    const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF1F5F9)),

                    _buildProfileOption(
                      icon: Icons.settings_rounded,
                      label: 'Configuración',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),

                    const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF1F5F9)),

                    _buildProfileOption(
                      icon: Icons.swap_horiz_rounded,
                      label: _convirtiendoACliente ? 'Cambiando a Cliente...' : 'Convertirme en Cliente',
                      textColor: AppColors.accentOrange,
                      iconColor: AppColors.accentOrange,
                      iconBgColor: AppColors.accentOrangeSoft.withOpacity(0.5),
                      trailing: _convirtiendoACliente
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.accentOrange,
                              ),
                            )
                          : null,
                      onTap: _convirtiendoACliente ? () {} : _confirmarCambioACliente,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await AuthService.logout();

                    if (!context.mounted) {
                      return;
                    }

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Cerrar Sesión',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
    Color? iconBgColor,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBgColor ?? AppColors.petrolBase.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppColors.petrolBase,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? AppColors.textPrimary,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: textColor != null ? textColor.withOpacity(0.6) : const Color(0xFF94A3B8),
                  size: 22,
                ),
          ],
        ),
      ),
    );
  }
  Widget _datoConductor(IconData icon, String titulo, String valor) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.petrolPale,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.petrolBase,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.slateGray,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _mostrarLicencias(BuildContext context) {
    String formatearFecha(dynamic f) {
      if (f == null) return 'No registrada';
      final s = f.toString();
      if (s.isEmpty) return 'No registrada';
      try {
        final dt = DateTime.parse(s).toLocal();
        const meses = [
          'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
          'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
        ];
        final dia = dt.day.toString().padLeft(2, '0');
        final mes = meses[dt.month - 1];
        return '$dia $mes ${dt.year}';
      } catch (_) {
        return s.split('T').first;
      }
    }

    // Extraer datos de la licencia del conductor
    final Map<String, dynamic> datos = _conductorData ?? {};

    // Extraer objeto de licencia si está en el arreglo 'licencias'
    Map<String, dynamic> primeraLicencia = {};
    if (datos['licencias'] is List && (datos['licencias'] as List).isNotEmpty) {
      final primerItem = (datos['licencias'] as List).first;
      if (primerItem is Map) {
        primeraLicencia = Map<String, dynamic>.from(primerItem);
      }
    }

    final String numLic = primeraLicencia['numero']?.toString() ??
        primeraLicencia['licencia']?.toString() ??
        datos['licencia']?.toString() ??
        _licencia;

    // Categorías con detalle
    List<Map<String, dynamic>> categoriasDetalle = [];
    final rawDetalle = primeraLicencia['categoriasDetalle'] ?? datos['categoriasDetalle'];
    if (rawDetalle is List && rawDetalle.isNotEmpty) {
      for (var item in rawDetalle) {
        if (item is Map) {
          categoriasDetalle.add(Map<String, dynamic>.from(item));
        }
      }
    }

    // Categorías generales
    List<String> categorias = [];
    final rawCats = primeraLicencia['categorias'] ??
        primeraLicencia['categoriasLicencia'] ??
        datos['categoriasLicencia'] ??
        datos['categorias'];
    if (rawCats is List && rawCats.isNotEmpty) {
      categorias = rawCats.map((c) => c.toString()).toList();
    } else if (primeraLicencia['categoria'] != null || datos['categoriaLicencia'] != null || _categoria.isNotEmpty) {
      final cat = (primeraLicencia['categoria'] ?? datos['categoriaLicencia'] ?? _categoria).toString();
      if (cat.isNotEmpty) categorias.add(cat);
    }
    if (categorias.isEmpty) categorias.add('B1');

    final String fExpPrincipal = formatearFecha(primeraLicencia['fechaExpedicion'] ?? datos['fechaExpedicion']);
    final String fVencPrincipal = formatearFecha(primeraLicencia['fechaVencimiento'] ?? datos['fechaVencimiento']);
    final String lugar = (primeraLicencia['lugarExpedicion'] ?? datos['lugarExpedicion'] ?? '').toString().trim();

    // Fotos frontal y trasera
    final String fotoFrontal = (primeraLicencia['fotoLicenciaFrontal'] ??
            datos['fotoLicenciaFrontal'] ??
            primeraLicencia['fotoLicencia'] ??
            datos['fotoLicencia'] ??
            '')
        .toString()
        .trim();

    final String fotoTrasera = (primeraLicencia['fotoLicenciaTrasera'] ??
            datos['fotoLicenciaTrasera'] ??
            '')
        .toString()
        .trim();

    void abrirVisorImagen(String url, String titulo) {
      if (url.isEmpty) return;
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.black87,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 48, 10),
                        child: Text(
                          titulo,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(24),
                            child: const Text('No se pudo cargar la imagen'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildFotoCard(String url, String etiqueta) {
      final bool tieneFoto = url.isNotEmpty;
      return Expanded(
        child: GestureDetector(
          onTap: tieneFoto ? () => abrirVisorImagen(url, etiqueta) : null,
          child: Container(
            height: 95,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (tieneFoto)
                    Image.network(
                      url,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_rounded, color: AppColors.slateGray),
                      ),
                    )
                  else
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_not_supported_outlined, size: 22, color: AppColors.slateGray),
                          SizedBox(height: 4),
                          Text(
                            'Sin foto',
                            style: TextStyle(fontSize: 10.5, color: AppColors.slateGray),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                      color: Colors.black.withOpacity(0.55),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (tieneFoto) ...[
                            const Icon(Icons.zoom_in, color: Colors.white, size: 12),
                            const SizedBox(width: 3),
                          ],
                          Flexible(
                            child: Text(
                              etiqueta,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mi Licencia',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.petrolPale,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '1 licencia',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.petrolBase,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderGray),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado con número de licencia y categorías en chips
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              numLic.isEmpty ? 'Sin registro' : numLic,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.petrolBase,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            children: categorias.map((cat) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.petrolPale,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  cat,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.petrolBase,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),

                      // Si hay detalle por categoría, mostrarlo
                      if (categoriasDetalle.isNotEmpty) ...[
                        const Text(
                          'Vigencia por Categoría',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slateGray,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...categoriasDetalle.map((det) {
                          final cName = det['categoria']?.toString() ?? 'B1';
                          final cExp = formatearFecha(det['fechaExpedicion']);
                          final cVenc = formatearFecha(det['fechaVencimiento']);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentOrangeSoft.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    cName,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accentOrange,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Exp: $cExp',
                                        style: const TextStyle(fontSize: 11.5, color: AppColors.slateGray),
                                      ),
                                      Text(
                                        'Venc: $cVenc',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                      ] else ...[
                        // Vigencia general
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Fecha de expedición', style: TextStyle(fontSize: 11.5, color: Colors.grey[500])),
                                const SizedBox(height: 2),
                                Text(fExpPrincipal, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Fecha de vencimiento', style: TextStyle(fontSize: 11.5, color: Colors.grey[500])),
                                const SizedBox(height: 2),
                                Text(fVencPrincipal, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                      ],

                      if (lugar.isNotEmpty) ...[
                        Row(
                          children: [
                            Text('Lugar de expedición: ', style: TextStyle(fontSize: 11.5, color: Colors.grey[500])),
                            Text(lugar, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Fotos frontal y trasera (más compactas, 95px de alto)
                      const Text(
                        'Fotos de la licencia',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateGray,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          buildFotoCard(fotoFrontal, 'Foto Frontal'),
                          const SizedBox(width: 10),
                          buildFotoCard(fotoTrasera, 'Foto Trasera'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.petrolBase,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Cerrar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SafeArea(child: SizedBox(height: 8)),
          ],
        ),
      ),
    );
  }
}
