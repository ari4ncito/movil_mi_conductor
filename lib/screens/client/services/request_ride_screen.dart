import 'package:flutter/material.dart';
import '../../../theme/mc_theme.dart';
import '../../../widgets/mc_ui.dart';
import '../client_home_screen.dart';

class AppColors {
  static const Color background = McColors.background;
  static const Color petrolDark = McColors.bgDeep;
  static const Color petrolBase = McColors.petrolBase;
  static const Color petrolLight = McColors.petrolLight;
  static const Color petrolPale = McColors.petrolPale;
  static const Color petrolTint = McColors.petrolTint;
  static const Color slateGray = McColors.textSecondary;
  static const Color borderGray = McColors.border;
  static const Color textPrimary = McColors.textPrimary;
  static const Color textSecondary = McColors.textSecondary;
  static const Color accentOrange = McColors.accent;
  static const Color accentOrangeDark = McColors.accentDeep;
  static const Color accentOrangeSoft = McColors.accentSoft;
  static const Color statusGreen = McColors.success;
  static const Color white = Colors.white;
}

class _ScenarioItem {
  final String number;
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;

  const _ScenarioItem({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
  });
}

class _HowStep {
  final String step;
  final String title;
  final String detail;
  final IconData icon;

  const _HowStep({
    required this.step,
    required this.title,
    required this.detail,
    required this.icon,
  });
}

class RequestRideScreen extends StatefulWidget {
  const RequestRideScreen({super.key});

  @override
  State<RequestRideScreen> createState() => _RequestRideScreenState();
}

class _RequestRideScreenState extends State<RequestRideScreen> {
  int _selectedStep = 0;
  int _selectedScenario = 0;
  final ScrollController _carouselController = ScrollController();

  static const List<_ScenarioItem> _scenarios = [
    _ScenarioItem(
      number: '01',
      title: 'Saliste a celebrar',
      subtitle: 'Brindaste con amigos y tu carro vuelve seguro a casa contigo.',
      tag: 'Nocturno',
      icon: Icons.nightlife_rounded,
    ),
    _ScenarioItem(
      number: '02',
      title: 'Cansancio físico',
      subtitle: 'Tras una jornada larga, deja que un profesional tome el volante.',
      tag: 'Comodidad',
      icon: Icons.airline_seat_recline_extra_rounded,
    ),
    _ScenarioItem(
      number: '03',
      title: 'Tu carro quedó lejos',
      subtitle: 'Recogemos tu vehículo en la oficina, parqueadero o domicilio.',
      tag: 'Traslado',
      icon: Icons.local_parking_rounded,
    ),
    _ScenarioItem(
      number: '04',
      title: 'Taller o aeropuerto',
      subtitle: 'Llevamos tu auto al punto que indiques con inspección fotográfica.',
      tag: 'Programado',
      icon: Icons.flight_takeoff_rounded,
    ),
  ];

  static const List<_HowStep> _steps = [
    _HowStep(
      step: '01',
      title: 'Solicita',
      detail: 'Elige tu vehículo registrado, indica punto de recogida y destino en segundos.',
      icon: Icons.edit_location_alt_rounded,
    ),
    _HowStep(
      step: '02',
      title: 'Inspección',
      detail: 'El conductor verifica y registra evidencia fotográfica del vehículo antes de salir.',
      icon: Icons.verified_user_rounded,
    ),
    _HowStep(
      step: '03',
      title: 'Ruta en vivo',
      detail: 'Visualiza el trayecto en tiempo real hasta la entrega segura en tu destino.',
      icon: Icons.route_rounded,
    ),
  ];

  @override
  void dispose() {
    _carouselController.dispose();
    super.dispose();
  }

  void _scrollScenarios(double delta) {
    if (!_carouselController.hasClients) return;
    final target = (_carouselController.offset + delta).clamp(
      0.0,
      _carouselController.position.maxScrollExtent,
    );
    _carouselController.animateTo(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _openRequestForm({String? tipoServicio}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ClientHomeScreen(
          tipoServicio: tipoServicio,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _LightUrbanPatternPainter(),
            ),
          ),
          SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        McAnimatedEntrance(child: _buildHeroCard()),
                        const SizedBox(height: 18),
                        McAnimatedEntrance(
                          delay: const Duration(milliseconds: 80),
                          child: _buildScenarioCarousel(),
                        ),
                        const SizedBox(height: 18),
                        McAnimatedEntrance(
                          delay: const Duration(milliseconds: 150),
                          child: _buildHowItWorksCard(),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomCtaBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: McColors.heroGradient,
        boxShadow: McColors.heroShadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -36,
              child: Container(
                width: 170,
                height: 170,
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
            Positioned(
              left: -40,
              bottom: -50,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      McColors.petrolLight.withValues(alpha: 0.32),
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
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              McPulseDot(color: McColors.accent, size: 6.5),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'CONDUCTOR ELEGIDO 24/7',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const McBrandLogo(size: 40),
                    ],
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: 'Arial',
                        color: Colors.white,
                        fontSize: 22.5,
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                        letterSpacing: -0.2,
                      ),
                      children: [
                        TextSpan(text: 'Tú disfruta el momento.\n'),
                        TextSpan(text: 'Te llevamos '),
                        TextSpan(
                          text: 'a casa',
                          style: TextStyle(
                            color: McColors.accent,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Un conductor verificado maneja tu propio vehículo hasta tu destino con ruta visible en todo momento.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12.8,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _heroTrustChip(
                        Icons.verified_rounded,
                        'Verificados',
                      ),
                      _heroTrustChip(
                        Icons.photo_camera_outlined,
                        'Inspección',
                      ),
                      _heroTrustChip(
                        Icons.my_location_rounded,
                        'Ruta en vivo',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroTrustChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: McColors.accent, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScenarioCarousel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  McEyebrow(text: 'Nuestro servicio'),
                  SizedBox(height: 4),
                  Text(
                    '¿Cuándo necesitas un conductor?',
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: McColors.bgDeep,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _carouselArrow(
              icon: Icons.chevron_left_rounded,
              onTap: () => _scrollScenarios(-220),
            ),
            const SizedBox(width: 6),
            _carouselArrow(
              icon: Icons.chevron_right_rounded,
              onTap: () => _scrollScenarios(220),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 158,
          child: ListView.separated(
            controller: _carouselController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _scenarios.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = _scenarios[index];
              final isSelected = _selectedScenario == index;
              return McPressable(
                onTap: () {
                  setState(() => _selectedScenario = index);
                  _openRequestForm(tipoServicio: 'Conductor Elegido - ${item.title}');
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 215,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: isSelected ? McColors.heroGradient : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? McColors.accent.withValues(alpha: 0.7)
                          : McColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? McColors.heroShadow()
                        : McColors.softCardShadow(opacity: 0.05),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? McColors.accent
                                  : McColors.petrolPale,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              item.icon,
                              size: 19,
                              color: isSelected
                                  ? McColors.bgDeep
                                  : McColors.petrolBase,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.14)
                                  : McColors.accentSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.number} · ${item.tag}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? McColors.accent
                                    : McColors.accentDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : McColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.8,
                          height: 1.32,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.78)
                              : McColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _carouselArrow({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return McPressable(
      onTap: onTap,
      pressedScale: 0.9,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: McColors.bgDeep,
          shape: BoxShape.circle,
          border: Border.all(
            color: McColors.accent.withValues(alpha: 0.45),
          ),
          boxShadow: McColors.softCardShadow(opacity: 0.12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildHowItWorksCard() {
    final activeStep = _steps[_selectedStep];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: McColors.border),
        boxShadow: McColors.softCardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const McEyebrow(text: 'Cómo funciona', color: McColors.petrolBase),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: McColors.accentSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'En minutos',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: McColors.accentDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_steps.length, (index) {
              final step = _steps[index];
              final selected = _selectedStep == index;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                  child: McPressable(
                    onTap: () => setState(() => _selectedStep = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? McColors.bgDeep
                            : McColors.petrolTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? McColors.accent
                              : McColors.border,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            step.icon,
                            size: 20,
                            color: selected
                                ? McColors.accent
                                : McColors.petrolBase,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            step.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? Colors.white
                                  : McColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Container(
              key: ValueKey(activeStep.step),
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: McColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: McColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: McColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        activeStep.step,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: McColors.bgDeep,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      activeStep.detail,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: McColors.textPrimary,
                        height: 1.38,
                      ),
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

  Widget _buildBottomCtaBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: McColors.border)),
        boxShadow: [
          BoxShadow(
            color: McColors.bgDeep.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: McPillButton(
        label: 'Solicita tu conductor',
        icon: Icons.north_east_rounded,
        onTap: () => _openRequestForm(),
      ),
    );
  }
}

/// Patrón urbano claro muy tenue para dar profundidad sin distraer.
class _LightUrbanPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = AppColors.petrolPale.withValues(alpha: 0.55)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final blockPaint = Paint()
      ..color = AppColors.petrolTint.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.56, 76, 52),
        const Radius.circular(14),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.64, size.height * 0.62, 86, 58),
        const Radius.circular(14),
      ),
      blockPaint,
    );

    final path1 = Path()
      ..moveTo(-20, size.height * 0.54)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.62,
        size.width + 20,
        size.height * 0.50,
      );
    canvas.drawPath(path1, roadPaint);

    final path2 = Path()
      ..moveTo(-20, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.70,
        size.width + 20,
        size.height * 0.80,
      );
    canvas.drawPath(path2, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
