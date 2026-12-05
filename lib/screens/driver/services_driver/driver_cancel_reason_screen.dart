import 'package:flutter/material.dart';
import '../../../theme/mc_theme.dart';
import '../../../widgets/mc_ui.dart';

class DriverCancelReasonScreen extends StatefulWidget {
  const DriverCancelReasonScreen({super.key});

  @override
  State<DriverCancelReasonScreen> createState() =>
      _DriverCancelReasonScreenState();
}

class _DriverCancelReasonScreenState extends State<DriverCancelReasonScreen> {
  String? _selectedReason;
  final TextEditingController _otherController = TextEditingController();
  final FocusNode _otherFocus = FocusNode();
  bool _submittedOnce = false;
  bool _otherTouched = false;

  final List<String> _reasons = [
    'El vehículo no está en las condiciones esperadas',
    'El cliente canceló la solicitud',
    'Urgencia personal',
    'Problemas mecánicos',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    _otherFocus.addListener(() {
      if (!_otherFocus.hasFocus && mounted) {
        setState(() => _otherTouched = true);
      }
    });
  }

  @override
  void dispose() {
    _otherFocus.dispose();
    _otherController.dispose();
    super.dispose();
  }

  String? _validateOther(String val) {
    final trimmed = val.trim();
    if (trimmed.isEmpty) {
      return 'Especifica el motivo de cancelación.';
    }
    if (trimmed.length < 5) {
      return 'Ingresa al menos 5 caracteres para explicar el motivo.';
    }
    return null;
  }

  bool get _isFormValid {
    if (_selectedReason == null) return false;
    if (_selectedReason == 'Otro') {
      return _validateOther(_otherController.text) == null;
    }
    return true;
  }

  void _confirmCancel() {
    setState(() {
      _submittedOnce = true;
      if (_selectedReason == 'Otro') {
        _otherTouched = true;
      }
    });

    if (!_isFormValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedReason == null
                ? 'Selecciona un motivo para cancelar el viaje.'
                : _validateOther(_otherController.text)!,
          ),
          backgroundColor: McColors.danger,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Viaje cancelado exitosamente!'),
      ),
    );
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final showReasonError = _submittedOnce && _selectedReason == null;
    final otherError = (_selectedReason == 'Otro' &&
            (_otherTouched || _submittedOnce))
        ? _validateOther(_otherController.text)
        : null;
    final hasOtherError = otherError != null;

    return Scaffold(
      backgroundColor: McColors.background,
      appBar: buildMcFormAppBar(
        context,
        title: 'Cancelar Viaje',
        subtitle: 'Indica el motivo para registrar la cancelación',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: showReasonError ? const Color(0xFFFFF5F6) : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: showReasonError ? McColors.danger : McColors.border,
                    width: showReasonError ? 1.5 : 1,
                  ),
                  boxShadow: McColors.softCardShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const McFormSectionHeader(
                      stepBadge: 'Motivo',
                      title: '¿Por qué deseas cancelar?',
                      subtitle:
                          'Selecciona una opción para notificar al sistema.',
                      icon: Icons.cancel_outlined,
                    ),
                    if (showReasonError) ...[
                      const SizedBox(height: 10),
                      const Row(
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 15, color: McColors.danger),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Debes seleccionar un motivo de cancelación.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: McColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    ..._reasons.map((reason) {
                      final isSelected = _selectedReason == reason;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: McPressable(
                          onTap: () {
                            setState(() {
                              _selectedReason = reason;
                              if (reason != 'Otro') {
                                _otherTouched = false;
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              gradient:
                                  isSelected ? McColors.heroGradient : null,
                              color: isSelected ? null : McColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? McColors.accent
                                    : (showReasonError
                                        ? McColors.danger.withValues(alpha: 0.45)
                                        : McColors.border),
                                width: isSelected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    reason,
                                    style: TextStyle(
                                      fontSize: 14.2,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : McColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? McColors.accent
                                        : Colors.white,
                                    border: Border.all(
                                      color: isSelected
                                          ? McColors.accent
                                          : McColors.border,
                                      width: 2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: McColors.bgDeep,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_selectedReason == 'Otro') ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _otherController,
                        focusNode: _otherFocus,
                        maxLines: 4,
                        onChanged: (_) {
                          setState(() => _otherTouched = true);
                        },
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: McColors.textPrimary,
                        ),
                        decoration: mcFormInputDecoration(
                          hintText: 'Especifica el motivo de cancelación...',
                          isError: hasOtherError,
                        ).copyWith(
                          errorText: otherError,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              McPressable(
                onTap: _confirmCancel,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: _isFormValid ? 1.0 : 0.7,
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.only(left: 22, right: 7),
                    decoration: BoxDecoration(
                      color: McColors.danger,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: McColors.danger.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Confirmar Cancelación',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
