import 'dart:async';
import 'package:flutter/material.dart';

import '/widgets/custom_text_field.dart';
import '../../services/auth_service.dart';
import '../../theme/mc_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/mc_ui.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const int _resendCooldownSeconds = 10;

  final TextEditingController _emailController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();

  Timer? _resendTimer;
  int _resendSeconds = 0;

  bool _isEmailSent = false;
  bool _isLoading = false;
  bool _touched = false;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && mounted) {
        setState(() {
          _touched = true;
          _emailError = AuthValidators.validateCorreo(_emailController.text);
        });
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailFocus.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() {
      _resendSeconds = _resendCooldownSeconds;
    });

    _resendTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_resendSeconds <= 1) {
          timer.cancel();
          setState(() {
            _resendSeconds = 0;
          });
        } else {
          setState(() {
            _resendSeconds -= 1;
          });
        }
      },
    );
  }

  String _extractErrorMessage(Object error) {
    if (error is AuthApiException) {
      return error.fieldErrors['correo'] ?? error.message;
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _sendResetLink() async {
    if (_isLoading) return;

    final validationError =
        AuthValidators.validateCorreo(_emailController.text);

    setState(() {
      _touched = true;
      _emailError = validationError;
    });

    if (validationError != null) return;

    final email = _emailController.text.trim().toLowerCase();

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.forgotPassword(email);

      if (!mounted) return;

      setState(() {
        _isEmailSent = true;
        _emailError = null;
      });
      _startResendCooldown();
    } catch (e) {
      if (!mounted) return;

      final message = _extractErrorMessage(e);
      setState(() {
        _emailError = message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: McColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendResetLink() async {
    if (_isLoading || _resendSeconds > 0) return;

    final validationError =
        AuthValidators.validateCorreo(_emailController.text);

    if (validationError != null) {
      setState(() {
        _isEmailSent = false;
        _touched = true;
        _emailError = validationError;
      });
      return;
    }

    final email = _emailController.text.trim().toLowerCase();

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.forgotPassword(email);

      if (!mounted) return;

      _startResendCooldown();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se ha enviado un nuevo enlace de recuperación.'),
          backgroundColor: McColors.petrolBase,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = _extractErrorMessage(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: McColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResendDisabled = _isLoading || _resendSeconds > 0;
    final isEmailValid = (_touched || _emailController.text.trim().isNotEmpty) &&
        _emailError == null &&
        AuthValidators.validateCorreo(_emailController.text) == null;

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
            top: -80,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    McColors.accent.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    McColors.petrolLight.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 42,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            McPressable(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                            const McBrandLogo(size: 44),
                          ],
                        ),
                        const SizedBox(height: 28),
                        McAnimatedEntrance(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const McEyebrow(text: 'Recuperación de acceso'),
                              const SizedBox(height: 10),
                              const Text(
                                '¿Olvidaste tu Contraseña?',
                                style: TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Ingresa tu correo electrónico y te enviaremos un enlace seguro para restablecer tu contraseña.',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: Colors.white.withValues(alpha: 0.72),
                                  height: 1.48,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        McAnimatedEntrance(
                          delay: const Duration(milliseconds: 90),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _isEmailSent
                                ? Container(
                                    key: const ValueKey('sent'),
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: McColors.cardDark,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: McColors.success
                                            .withValues(alpha: 0.45),
                                      ),
                                      boxShadow: McColors.heroShadow(),
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 78,
                                          height: 78,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: McColors.accentGradient,
                                            boxShadow: McColors.accentShadow(),
                                          ),
                                          child: const Icon(
                                            Icons.mark_email_read_rounded,
                                            color: McColors.bgDeep,
                                            size: 38,
                                          ),
                                        ),
                                        const SizedBox(height: 22),
                                        const Text(
                                          '¡Enlace enviado!',
                                          style: TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Hemos enviado un enlace de restablecimiento a\n${_emailController.text.trim().toLowerCase()}',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            color: Colors.white
                                                .withValues(alpha: 0.74),
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(height: 26),
                                        McPillButton(
                                          label: 'Volver al Inicio de Sesión',
                                          icon: Icons.login_rounded,
                                          onTap: () =>
                                              Navigator.of(context).pop(),
                                        ),
                                        const SizedBox(height: 14),
                                        TextButton(
                                          onPressed: isResendDisabled
                                              ? null
                                              : _resendResetLink,
                                          child: Text(
                                            _isLoading
                                                ? 'Enviando...'
                                                : _resendSeconds > 0
                                                    ? 'Reenviar enlace (${_resendSeconds}s)'
                                                    : 'Reenviar enlace',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: isResendDisabled
                                                  ? Colors.white
                                                      .withValues(alpha: 0.35)
                                                  : McColors.accent,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Container(
                                    key: const ValueKey('form'),
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(22),
                                    decoration: BoxDecoration(
                                      color: McColors.cardDark,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.1),
                                      ),
                                      boxShadow: McColors.heroShadow(),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        CustomTextField(
                                          darkTheme: true,
                                          labelText: 'CORREO ELECTRÓNICO',
                                          hintText: 'ejemplo@dominio.com',
                                          prefixIcon: Icons.email_outlined,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          controller: _emailController,
                                          focusNode: _emailFocus,
                                          errorText: _emailError,
                                          isValid: isEmailValid,
                                          onChanged: (val) {
                                            setState(() {
                                              _touched = true;
                                              _emailError = AuthValidators
                                                  .validateCorreo(val);
                                            });
                                          },
                                        ),
                                        const SizedBox(height: 24),
                                        McPillButton(
                                          label: 'Enviar Enlace',
                                          icon: Icons.send_rounded,
                                          isLoading: _isLoading,
                                          onTap:
                                              _isLoading ? null : _sendResetLink,
                                        ),
                                      ],
                                    ),
                                  ),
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
      ),
    );
  }
}
