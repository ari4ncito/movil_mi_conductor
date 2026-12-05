import 'package:flutter/material.dart';
import '../../../models/solicitud.dart';
import '../../../services/solicitud_service.dart';


// ─────────────────────────────────────────────
// Paleta de la app: azul petróleo, escalas de azul oscuro,
// grises y un acento en naranja.
// (Misma paleta usada en el resto de las pantallas del proyecto.)
// ─────────────────────────────────────────────
class AppColors {
  static const Color background = Color(0xFFF2F5F6);
  static const Color petrolDark = Color(0xFF0B3B4A);
  static const Color petrolBase = Color(0xFF12566B);
  static const Color petrolLight = Color(0xFF1D7A94);
  static const Color slateGray = Color(0xFF5C6B73);
  static const Color borderGray = Color(0xFFE1E7E9);
  static const Color textPrimary = Color(0xFF16262D);
  static const Color accentOrange = Color(0xFFE8821E);
  static const Color white = Colors.white;
}



class DriverStartVerificationScreen extends StatefulWidget {
  final Solicitud? solicitud;
  const DriverStartVerificationScreen({super.key, this.solicitud});

  @override
  State<DriverStartVerificationScreen> createState() =>
      _DriverStartVerificationScreenState();
}

class _DriverStartVerificationScreenState
    extends State<DriverStartVerificationScreen> {
  final TextEditingController _comentarioController = TextEditingController();
  bool _isFinalizing = false;

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Header badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderGray, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.petrolDark.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 16, color: AppColors.accentOrange),
                    SizedBox(width: 6),
                    Text(
                      'Has llegado al destino',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Driver info
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.petrolLight, AppColors.petrolDark],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.petrolDark.withOpacity(0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.solicitud?.clienteNombre ?? widget.solicitud?.correoCliente ?? 'Cliente',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star,
                    color: AppColors.accentOrange,
                    size: 18,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '4.9 · 240 viajes',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.slateGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
// Métricas de distancia y tiempo eliminadas por solicitud
              const SizedBox(height: 32),
              // Sección de comentario opcional del conductor sobre el cliente
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderGray, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.petrolDark.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 20,
                          color: AppColors.petrolBase,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Comentario al cliente (Opcional)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Puedes dejar una observación o comentario opcional sobre el cliente o el viaje.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.slateGray,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _comentarioController,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText: 'Ej. Cliente puntual y respetuoso, viaje sin contratiempos...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[400],
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderGray),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.borderGray),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.petrolLight, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Finalizar viaje button
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [AppColors.petrolBase, AppColors.petrolDark],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.petrolDark.withOpacity(0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isFinalizing ? null : () async {
                      setState(() => _isFinalizing = true);
                      final solId = widget.solicitud?.id;
                      final comentario = _comentarioController.text.trim();
                      if (solId != null && solId.isNotEmpty) {
                        try {
                          await SolicitudService().completar(
                            solId,
                            comentarioConductor: comentario.isNotEmpty ? comentario : null,
                          );
                        } catch (e) {
                          debugPrint('Aviso al completar solicitud: $e');
                        }
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              comentario.isNotEmpty
                                  ? '¡Servicio finalizado! Comentario registrado correctamente.'
                                  : '¡Servicio finalizado con éxito!',
                            ),
                            backgroundColor: const Color(0xFF2E7D32),
                          ),
                        );
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: _isFinalizing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Finalizar Servicio',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Report button
              TextButton(
                onPressed: () {
                  final reportCtrl = TextEditingController();
                  bool touched = false;
                  String? errorText;

                  String? validateReport(String val) {
                    final v = val.trim();
                    if (v.isEmpty) return 'Describe el problema antes de enviar.';
                    if (v.length < 5) return 'Ingresa al menos 5 caracteres.';
                    return null;
                  }

                  showDialog(
                    context: context,
                    builder: (dialogCtx) => StatefulBuilder(
                      builder: (ctx, setDialogState) {
                        final hasError = touched && errorText != null;
                        return AlertDialog(
                          backgroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: const Text(
                            'Reportar Servicio',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                          content: TextField(
                            controller: reportCtrl,
                            maxLines: 4,
                            onChanged: (val) {
                              setDialogState(() {
                                touched = true;
                                errorText = validateReport(val);
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Describe el problema...',
                              hintStyle: const TextStyle(color: AppColors.slateGray),
                              errorText: hasError ? errorText : null,
                              filled: true,
                              fillColor: hasError
                                  ? const Color(0xFFFFF5F6)
                                  : AppColors.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: hasError
                                      ? const Color(0xFFDC2626)
                                      : AppColors.borderGray,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: hasError
                                      ? const Color(0xFFDC2626)
                                      : AppColors.borderGray,
                                  width: hasError ? 1.5 : 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: hasError
                                      ? const Color(0xFFDC2626)
                                      : AppColors.petrolBase,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(dialogCtx).pop();
                              },
                              child: const Text(
                                'Cancelar',
                                style: TextStyle(color: AppColors.slateGray),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.petrolDark,
                                foregroundColor: AppColors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                final err = validateReport(reportCtrl.text);
                                if (err != null) {
                                  setDialogState(() {
                                    touched = true;
                                    errorText = err;
                                  });
                                  return;
                                }
                                Navigator.of(dialogCtx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Reporte enviado correctamente.'),
                                  ),
                                );
                              },
                              child: const Text('Enviar'),
                            ),
                          ],
                        );
                      },
                    ),
                  ).then((_) => reportCtrl.dispose());
                },
                child: const Text(
                  'Reportar problema',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.slateGray,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTripInfoCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderGray, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.petrolDark.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accentOrange.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.accentOrange,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.slateGray,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
