import 'package:flutter/material.dart';
import '../driver/services_driver/driver_vehicle_delivery_verification.dart';

class ArrivedDestinationScreen extends StatefulWidget {
  const ArrivedDestinationScreen({super.key});

  @override
  State<ArrivedDestinationScreen> createState() => _ArrivedDestinationScreenState();
}

class _ArrivedDestinationScreenState extends State<ArrivedDestinationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'Has llegado al destino',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Passenger info
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF8A00),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'María González',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.star,
                    color: Color(0xFFFFB800),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '4.9 · 240 viajes',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Distance and time cards
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTripInfoCard(
                    icon: Icons.map,
                    value: '18.4 km',
                    label: 'Distancia',
                  ),
                  const SizedBox(width: 16),
                  _buildTripInfoCard(
                    icon: Icons.access_time,
                    value: '32 min',
                    label: 'Tiempo',
                  ),
                ],
              ),
              const SizedBox(height: 40),
              // Finalizar viaje button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const DriverVehicleDeliveryVerification(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8A00),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Continuar',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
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
                    final trimmed = val.trim();
                    if (trimmed.isEmpty) {
                      return 'Describe el problema para poder enviar el reporte.';
                    }
                    if (trimmed.length < 5) {
                      return 'Ingresa al menos 5 caracteres.';
                    }
                    return null;
                  }

                  showDialog(
                    context: context,
                    builder: (dialogCtx) => StatefulBuilder(
                      builder: (ctx, setDialogState) {
                        final hasError = touched && errorText != null;
                        return AlertDialog(
                          title: const Text('Reportar Servicio'),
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
                              errorText: touched ? errorText : null,
                              filled: true,
                              fillColor: hasError
                                  ? const Color(0xFFFFF5F6)
                                  : Colors.white,
                              border: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: hasError ? Colors.red : Colors.grey,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: hasError ? Colors.red : Colors.grey,
                                  width: hasError ? 1.5 : 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: hasError
                                      ? Colors.red
                                      : const Color(0xFFFF8A00),
                                  width: 1.8,
                                ),
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(dialogCtx).pop();
                              },
                              child: const Text('Cancelar'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF8A00),
                                foregroundColor: Colors.white,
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
                              },
                              child: const Text('Enviar'),
                            ),
                          ],
                        );
                      },
                    ),
                  ).then((_) => reportCtrl.dispose());
                },
                child: Text(
                  'Reportar problema',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFFFF8A00),
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
