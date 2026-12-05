import 'package:flutter/material.dart';

import '/widgets/custom_text_field.dart';
import '../../services/auth_service.dart';
import '../../theme/mc_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/mc_ui.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmarPasswordController =
      TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmarFocus = FocusNode();

  bool _isLoading = false;
  bool _passwordUpdated = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _passwordTouched = false;
  bool _confirmTouched = false;
  String? _passwordError;
  String? _confirmError;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus && mounted) {
        setState(() {
          _passwordTouched = true;
          _passwordError =
              AuthValidators.validateNewPassword(_passwordController.text);
        });
      }
    });
    _confirmarFocus.addListener(() {
      if (!_confirmarFocus.hasFocus && mounted) {
        setState(() {
          _confirmTouched = true;
          _confirmError = AuthValidators.validateConfirmPassword(
            _confirmarPasswordController.text,
            _passwordController.text,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmarFocus.dispose();
    _passwordController.dispose();
    _confirmarPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final password = _passwordController.text;
    final confirmarPassword = _confirmarPasswordController.text;

    final passErr = AuthValidators.validateNewPassword(password);
    final confirmErr =
        AuthValidators.validateConfirmPassword(confirmarPassword, password);

    setState(() {
      _passwordTouched = true;
      _confirmTouched = true;
      _passwordError = passErr;
      _confirmError = confirmErr;
    });

    if (passErr != null || confirmErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(passErr ?? confirmErr!),
          backgroundColor: McColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.resetPassword(
        token: widget.token,
        password: password,
      );

      if (!mounted) return;

      setState(() {
        _passwordUpdated = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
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

  void _volverLogin() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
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
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      McPressable(
                        onTap: _volverLogin,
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
                  if (!_passwordUpdated) ...[
                    McAnimatedEntrance(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const McEyebrow(text: 'Seguridad de la cuenta'),
                          const SizedBox(height: 10),
                          const Text(
                            'Nueva Contraseña',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Crea una nueva contraseña segura para tu cuenta de Mi Conductor.',
                            style: TextStyle(
                              fontSize: 14.5,
                              color: Colors.white.withValues(alpha: 0.72),
                              height: 1.48,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    McAnimatedEntrance(
                      delay: const Duration(milliseconds: 90),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: McColors.cardDark,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          boxShadow: McColors.heroShadow(),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CustomTextField(
                              darkTheme: true,
                              labelText: 'NUEVA CONTRASEÑA',
                              hintText: 'Mínimo 6 caracteres',
                              prefixIcon: Icons.lock_outlined,
                              suffixIcon: _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              obscureText: _obscurePassword,
                              requiredMark: true,
                              focusNode: _passwordFocus,
                              errorText:
                                  _passwordTouched ? _passwordError : null,
                              isValid: _passwordTouched &&
                                  _passwordError == null &&
                                  _passwordController.text.isNotEmpty,
                              onSuffixIconTap: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              onChanged: (val) {
                                setState(() {
                                  _passwordTouched = true;
                                  _passwordError =
                                      AuthValidators.validateNewPassword(val);
                                  if (_confirmTouched ||
                                      _confirmarPasswordController
                                          .text.isNotEmpty) {
                                    _confirmTouched = true;
                                    _confirmError =
                                        AuthValidators.validateConfirmPassword(
                                      _confirmarPasswordController.text,
                                      val,
                                    );
                                  }
                                });
                              },
                              controller: _passwordController,
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              darkTheme: true,
                              labelText: 'CONFIRMAR CONTRASEÑA',
                              hintText: 'Repite tu contraseña',
                              prefixIcon: Icons.lock_outlined,
                              suffixIcon: _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              obscureText: _obscureConfirmPassword,
                              requiredMark: true,
                              focusNode: _confirmarFocus,
                              errorText:
                                  _confirmTouched ? _confirmError : null,
                              isValid: _confirmTouched &&
                                  _confirmError == null &&
                                  _confirmarPasswordController.text.isNotEmpty,
                              onSuffixIconTap: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              onChanged: (val) {
                                setState(() {
                                  _confirmTouched = true;
                                  _confirmError =
                                      AuthValidators.validateConfirmPassword(
                                    val,
                                    _passwordController.text,
                                  );
                                });
                              },
                              controller: _confirmarPasswordController,
                            ),
                            const SizedBox(height: 26),
                            McPillButton(
                              label: 'Cambiar Contraseña',
                              icon: Icons.check_rounded,
                              isLoading: _isLoading,
                              onTap: _isLoading ? null : _resetPassword,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    McAnimatedEntrance(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: McColors.cardDark,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: McColors.success.withValues(alpha: 0.45),
                          ),
                          boxShadow: McColors.heroShadow(),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: McColors.success.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      McColors.success.withValues(alpha: 0.5),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.check_circle_rounded,
                                color: McColors.success,
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 22),
                            const Text(
                              '¡Contraseña actualizada!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Tu contraseña ha sido cambiada correctamente. Ya puedes iniciar sesión con tu nueva contraseña.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.72),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 26),
                            McPillButton(
                              label: 'Volver al Inicio de Sesión',
                              icon: Icons.login_rounded,
                              onTap: _volverLogin,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
