import 'package:flutter/material.dart';
import '../theme/mc_theme.dart';

/// Contenedor interactivo con respuesta táctil suave (escala al presionar).
class McPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final BorderRadius? borderRadius;

  const McPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.972,
    this.borderRadius,
  });

  @override
  State<McPressable> createState() => _McPressableState();
}

class _McPressableState extends State<McPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Entrada animada suave (fade + desplazamiento vertical) para secciones y tarjetas.
class McAnimatedEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const McAnimatedEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 18,
  });

  @override
  State<McAnimatedEntrance> createState() => _McAnimatedEntranceState();
}

class _McAnimatedEntranceState extends State<McAnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Indicador pulsante en vivo (verde en línea / naranja activo), estilo landing.
class McPulseDot extends StatefulWidget {
  final Color color;
  final double size;

  const McPulseDot({
    super.key,
    this.color = McColors.accent,
    this.size = 8,
  });

  @override
  State<McPulseDot> createState() => _McPulseDotState();
}

class _McPulseDotState extends State<McPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2.2,
      height: widget.size * 2.2,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final v = _controller.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 0.9 + (v * 1.3),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: (1 - v) * 0.45),
                  ),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Eyebrow característico de la landing ("— NUESTRO SERVICIO").
class McEyebrow extends StatelessWidget {
  final String text;
  final Color color;

  const McEyebrow({
    super.key,
    required this.text,
    this.color = McColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 1.5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ),
      ],
    );
  }
}

/// Botón píldora con círculo de flecha diagonal idéntico a la landing web.
class McPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  final bool isLoading;
  final bool darkVariant;

  const McPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.north_east_rounded,
    this.isLoading = false,
    this.darkVariant = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = darkVariant ? McColors.bgDeep : McColors.accent;
    final fgColor = darkVariant ? Colors.white : McColors.bgDeep;
    final badgeBg = darkVariant ? McColors.accent : McColors.bgDeep;
    final badgeFg = darkVariant ? McColors.bgDeep : McColors.accent;

    return McPressable(
      onTap: isLoading ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: onTap == null ? 0.55 : 1.0,
        child: Container(
          height: 54,
          padding: const EdgeInsets.only(left: 22, right: 7),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(999),
            boxShadow: darkVariant ? McColors.heroShadow() : McColors.accentShadow(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: isLoading
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: badgeFg,
                        ),
                      )
                    : Icon(icon, color: badgeFg, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Logo circular oficial de Mi Conductor con halo elegante.
class McBrandLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const McBrandLogo({
    super.key,
    this.size = 44,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [McColors.accent, McColors.petrolLight],
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: McColors.accent.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/logo_mi_conductor.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: McColors.bgDeep,
            child: Icon(
              Icons.directions_car_filled_rounded,
              color: McColors.accent,
              size: size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Radar pulsante animado para la espera de solicitudes del conductor.
class McAnimatedRadar extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;

  const McAnimatedRadar({
    super.key,
    this.icon = Icons.radar_rounded,
    this.color = McColors.accent,
    this.size = 116,
  });

  @override
  State<McAnimatedRadar> createState() => _McAnimatedRadarState();
}

class _McAnimatedRadarState extends State<McAnimatedRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final v1 = _controller.value;
          final v2 = (_controller.value + 0.5) % 1.0;

          Widget ring(double progress) {
            return Transform.scale(
              scale: 0.55 + (progress * 0.65),
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withValues(alpha: (1 - progress) * 0.45),
                    width: 2,
                  ),
                  color: widget.color.withValues(alpha: (1 - progress) * 0.08),
                ),
              ),
            );
          }

          return Stack(
            alignment: Alignment.center,
            children: [
              ring(v1),
              ring(v2),
              Container(
                width: widget.size * 0.58,
                height: widget.size * 0.58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [McColors.bgDeep, McColors.petrolBase],
                  ),
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.55),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  widget.icon,
                  color: widget.color,
                  size: widget.size * 0.30,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// AppBar corporativo en azul petróleo profundo para pantallas de formularios.
PreferredSizeWidget buildMcFormAppBar(
  BuildContext context, {
  required String title,
  String? subtitle,
  VoidCallback? onBack,
  List<Widget>? actions,
}) {
  return AppBar(
    toolbarHeight: subtitle != null ? 70 : 62,
    elevation: 0,
    scrolledUnderElevation: 0,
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
            right: -36,
            top: -36,
            child: Container(
              width: 140,
              height: 140,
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
    leadingWidth: 64,
    leading: Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Center(
        child: McPressable(
          onTap: onBack ??
              () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
      ),
    ),
    titleSpacing: 6,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    ),
    actions: actions,
  );
}

/// Encabezado de sección profesional con insignia numerada o ícono y acento naranja.
class McFormSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? stepBadge;

  const McFormSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.stepBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: McColors.heroGradient,
                borderRadius: BorderRadius.circular(11),
                boxShadow: [
                  BoxShadow(
                    color: McColors.bgDeep.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: McColors.accent, size: 18),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (stepBadge != null)
                    Text(
                      stepBadge!.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: McColors.accentDeep,
                      ),
                    ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: McColors.bgDeep,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 12.2,
              color: McColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

/// Decoración unificada y profesional para inputs de formularios claros en Mi Conductor.
InputDecoration mcFormInputDecoration({
  String? labelText,
  Widget? label,
  String? hintText,
  IconData? prefixIcon,
  Color iconColor = McColors.petrolBase,
  Widget? suffixIcon,
  bool readOnly = false,
  bool isError = false,
  Color? borderColor,
}) {
  final effectiveIconColor =
      isError ? McColors.danger : (readOnly ? McColors.textSecondary : iconColor);
  final effectiveBorderColor = isError
      ? McColors.danger
      : (borderColor ?? (readOnly ? McColors.border : const Color(0xFFD5E0E4)));
  final effectiveFocusedBorderColor = isError
      ? McColors.danger
      : (readOnly ? McColors.border : McColors.petrolBase);

  return InputDecoration(
    labelText: label == null ? labelText : null,
    label: label,
    hintText: hintText,
    hintStyle: TextStyle(
      color: McColors.textSecondary.withValues(alpha: 0.6),
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
    ),
    labelStyle: TextStyle(
      color: isError ? McColors.danger : McColors.textSecondary,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
    ),
    floatingLabelStyle: TextStyle(
      color: isError
          ? McColors.danger
          : (readOnly ? McColors.textSecondary : McColors.bgDeep),
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
    ),
    prefixIcon: prefixIcon != null
        ? Padding(
            padding: const EdgeInsets.only(left: 10, right: 8),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isError
                    ? McColors.danger.withValues(alpha: 0.12)
                    : (readOnly
                        ? McColors.border.withValues(alpha: 0.5)
                        : iconColor.withValues(alpha: 0.11)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                prefixIcon,
                color: effectiveIconColor,
                size: 18,
              ),
            ),
          )
        : null,
    prefixIconConstraints:
        prefixIcon != null ? const BoxConstraints(minWidth: 52, minHeight: 38) : null,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: isError
        ? const Color(0xFFFFF5F6)
        : (readOnly ? const Color(0xFFEDF2F4) : const Color(0xFFF7FAFB)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: effectiveBorderColor, width: isError ? 1.5 : 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: effectiveBorderColor,
        width: isError ? 1.5 : 1,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: effectiveFocusedBorderColor,
        width: readOnly ? 1 : 2,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: McColors.danger, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: McColors.danger, width: 2),
    ),
    errorStyle: const TextStyle(
      color: McColors.danger,
      fontSize: 11.8,
      fontWeight: FontWeight.w600,
    ),
  );
}

/// Visor de imagen interactivo a pantalla completa con zoom táctil, doble toque y controles +/-.
Future<void> showMcImageZoomDialog(
  BuildContext context, {
  required String title,
  String? imageUrl,
  ImageProvider? imageProvider,
}) {
  final provider = imageProvider ??
      ((imageUrl != null && imageUrl.isNotEmpty)
          ? NetworkImage(imageUrl)
          : null);
  if (provider == null) return Future.value();

  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.9),
    builder: (ctx) => _McImageZoomDialog(
      title: title,
      imageProvider: provider,
    ),
  );
}

class _McImageZoomDialog extends StatefulWidget {
  final String title;
  final ImageProvider imageProvider;

  const _McImageZoomDialog({
    required this.title,
    required this.imageProvider,
  });

  @override
  State<_McImageZoomDialog> createState() => _McImageZoomDialogState();
}

class _McImageZoomDialogState extends State<_McImageZoomDialog> {
  final TransformationController _controller = TransformationController();
  double _currentScale = 1.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setScale(double targetScale) {
    final clamped = targetScale.clamp(1.0, 5.0);
    setState(() {
      _currentScale = clamped;
      _controller.value = Matrix4.diagonal3Values(clamped, clamped, 1.0);
    });
  }

  void _toggleDoubleTapZoom() {
    if (_currentScale > 1.2) {
      _setScale(1.0);
    } else {
      _setScale(2.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(14),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTap: _toggleDoubleTapZoom,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  color: McColors.bgDarker,
                  child: InteractiveViewer(
                    transformationController: _controller,
                    minScale: 0.85,
                    maxScale: 5.0,
                    onInteractionEnd: (_) {
                      final s = _controller.value.getMaxScaleOnAxis();
                      if (mounted) {
                        setState(() => _currentScale = s.clamp(1.0, 5.0));
                      }
                    },
                    child: Center(
                      child: Image(
                        image: widget.imageProvider,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white54,
                              size: 48,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No se pudo cargar la imagen',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Barra superior
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: McColors.bgDeep.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.zoom_in_rounded,
                    color: McColors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  McPressable(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Controles inferiores de zoom
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: McColors.bgDeep.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Alejar',
                      onPressed: _currentScale > 1.05
                          ? () => _setScale(_currentScale - 0.5)
                          : null,
                      icon: const Icon(
                        Icons.zoom_out_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: McColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${(_currentScale * 100).round()}%',
                        style: const TextStyle(
                          color: McColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Acercar',
                      onPressed: _currentScale < 4.95
                          ? () => _setScale(_currentScale + 0.5)
                          : null,
                      icon: const Icon(
                        Icons.zoom_in_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Restablecer',
                      onPressed: () => _setScale(1.0),
                      icon: const Icon(
                        Icons.fit_screen_rounded,
                        color: Colors.white70,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

