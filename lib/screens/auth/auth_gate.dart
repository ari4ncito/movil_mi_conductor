import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/fcm_service.dart';
import '../../theme/mc_theme.dart';
import '../../widgets/mc_ui.dart';
import '../client/client_section.dart';
import '../driver/driver_section.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _verificarSesion();
  }

  Future<void> _verificarSesion() async {
    final tieneSesion = await AuthService.tieneSesion();

    if (!tieneSesion) {
      _irA(const LoginScreen());
      return;
    }

    final usuario = await AuthService.obtenerUsuario();

    if (usuario == null) {
      await AuthService.logout();
      _irA(const LoginScreen());
      return;
    }

    // Registrar o refrescar token FCM para el usuario con sesión activa
    try {
      FcmService().registrarDispositivo();
    } catch (_) {}

    final rol = usuario['rol'];

    if (rol == 'CLIENTE') {
      _irA(
        const ClientSection(
          isGuest: false,
        ),
      );
    } else if (rol == 'CONDUCTOR') {
      _irA(
        const DriverSection(),
      );
    } else {
      await AuthService.logout();
      _irA(const LoginScreen());
    }
  }

  void _irA(Widget pantalla) {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (_, __, ___) => pantalla,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: McColors.bgDeep,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: McColors.authBgGradient,
            ),
          ),
          Positioned(
            top: -90,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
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
            bottom: -110,
            left: -70,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    McColors.petrolLight.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: McAnimatedEntrance(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const McBrandLogo(size: 86),
                  const SizedBox(height: 20),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                      children: [
                        TextSpan(text: 'Mi Conductor'),
                        TextSpan(
                          text: '.',
                          style: TextStyle(color: McColors.accent),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'CONDUCCIÓN SEGURA',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.8,
                      color: Colors.white.withValues(alpha: 0.62),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: McColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
