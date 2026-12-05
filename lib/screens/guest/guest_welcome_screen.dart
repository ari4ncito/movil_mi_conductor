import 'package:flutter/material.dart';
import '../../theme/mc_theme.dart';
import '../../widgets/mc_ui.dart';
import 'guest_ride_form_screen.dart';

class AppColors {
  static const Color background = McColors.background;
  static const Color petrolDark = McColors.bgDeep;
  static const Color petrolBase = McColors.petrolBase;
  static const Color petrolLight = McColors.petrolLight;
  static const Color petrolPale = McColors.petrolPale;
  static const Color slateGray = McColors.textSecondary;
  static const Color borderGray = McColors.border;
  static const Color textPrimary = McColors.textPrimary;
  static const Color textSecondary = McColors.textSecondary;
  static const Color accentOrange = McColors.accent;
  static const Color accentOrangeDark = McColors.accentDeep;
  static const Color accentOrangeSoft = McColors.accentSoft;
  static const Color white = Colors.white;
}

class GuestWelcomeScreen extends StatelessWidget {
  const GuestWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.44,
            child: Container(
              decoration: const BoxDecoration(
                gradient: McColors.heroGradient,
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -50,
                    top: -40,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            McColors.accent.withValues(alpha: 0.24),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: GuestMapGridPainter(),
                    size: Size.infinite,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      McPressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const McBrandLogo(size: 32, showGlow: false),
                          const SizedBox(width: 9),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.3,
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
                        ],
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: McAnimatedEntrance(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: McColors.accent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: McColors.accent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              McPulseDot(color: McColors.accent, size: 6),
                              SizedBox(width: 6),
                              Text(
                                'ACCESO INVITADO',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                            children: [
                              TextSpan(text: 'Solicita tu '),
                              TextSpan(
                                text: 'conductor',
                                style: TextStyle(
                                  color: McColors.accent,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              TextSpan(text: '.'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Elige la modalidad para continuar sin iniciar sesión.',
                          style: TextStyle(
                            fontSize: 13.8,
                            color: Colors.white.withValues(alpha: 0.8),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: McColors.bgDeep.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const McEyebrow(
                            text: 'Modalidad de servicio',
                            color: McColors.petrolBase,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '¿Para quién es el servicio?',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: McColors.bgDeep,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Selecciona la opción que mejor se adapte a tu necesidad:',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          McAnimatedEntrance(
                            delay: const Duration(milliseconds: 70),
                            child: _buildOptionCard(
                              context: context,
                              title: 'Solicitar a nombre propio',
                              subtitle:
                                  'El servicio será para ti. Un profesional conduce tu propio vehículo.',
                              icon: Icons.person_rounded,
                              tag: 'Recomendado',
                              isHighlighted: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const GuestRideFormScreen(
                                      isForThirdParty: false,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          McAnimatedEntrance(
                            delay: const Duration(milliseconds: 140),
                            child: _buildOptionCard(
                              context: context,
                              title: 'Solicitar para un tercero',
                              subtitle:
                                  'Registra los datos del beneficiario que recibirá el servicio y tus datos de contacto.',
                              icon: Icons.people_alt_rounded,
                              tag: 'Tercero',
                              isHighlighted: false,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const GuestRideFormScreen(
                                      isForThirdParty: true,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          McAnimatedEntrance(
                            delay: const Duration(milliseconds: 200),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: McColors.border),
                                boxShadow: McColors.softCardShadow(opacity: 0.04),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: McColors.petrolPale,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      Icons.verified_user_rounded,
                                      color: McColors.petrolBase,
                                      size: 23,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Conductores Certificados',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: McColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          'Validación de antecedentes, licencia al día e inspección fotográfica en cada viaje.',
                                          style: TextStyle(
                                            fontSize: 11.8,
                                            color: McColors.textSecondary,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String tag,
    required bool isHighlighted,
    required VoidCallback onTap,
  }) {
    return McPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: isHighlighted ? McColors.heroGradient : null,
          color: isHighlighted ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isHighlighted
                ? McColors.accent.withValues(alpha: 0.65)
                : McColors.border,
            width: isHighlighted ? 1.5 : 1,
          ),
          boxShadow: isHighlighted
              ? McColors.heroShadow()
              : McColors.softCardShadow(opacity: 0.05),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isHighlighted ? McColors.accent : McColors.petrolPale,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isHighlighted ? McColors.bgDeep : McColors.petrolBase,
                size: 26,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: isHighlighted
                                ? Colors.white
                                : McColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? McColors.accent.withValues(alpha: 0.2)
                              : McColors.petrolPale,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isHighlighted
                                ? McColors.accent
                                : McColors.petrolBase,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.4,
                      color: isHighlighted
                          ? Colors.white.withValues(alpha: 0.78)
                          : McColors.textSecondary,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isHighlighted
                    ? Colors.white.withValues(alpha: 0.12)
                    : McColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.north_east_rounded,
                color: isHighlighted ? McColors.accent : McColors.petrolBase,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GuestMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
