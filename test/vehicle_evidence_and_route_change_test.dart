import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_conductor/models/novedad.dart';
import 'package:mi_conductor/models/solicitud.dart';
import 'package:mi_conductor/services/novedad_service.dart';
import 'package:mi_conductor/services/servicio_service.dart';
import 'package:mi_conductor/widgets/route_change_detail_sheet.dart';
import 'package:mi_conductor/widgets/vehicle_evidence_gallery_sheet.dart';

class _FakeServicioService extends ServicioService {
  final EvidenciasServicio response;
  _FakeServicioService(this.response);

  @override
  Future<EvidenciasServicio> obtenerEvidenciasPorSolicitud(
    String solicitudId, {
    String? estadoSolicitudFallback,
  }) async {
    return response;
  }
}

class _FakeNovedadService extends NovedadService {
  final List<Novedad> novedades;
  _FakeNovedadService(this.novedades);

  @override
  Future<List<Novedad>> obtenerNovedadesPorSolicitud(String id) async {
    return novedades;
  }
}

void main() {
  group('Tarea 1 — Evidencias fotográficas del vehículo (Cliente)', () {
    testWidgets(
      'Servicio en curso: deshabilita botón de entrega con texto informativo',
      (tester) async {
        final fake = _FakeServicioService(
          EvidenciasServicio(
            servicioId: 'serv1',
            solicitudId: 'sol1',
            estadoSolicitud: 'EN_PROCESO',
            estadoServicio: 'ACTIVO',
            fotosInicio: [
              FotoEvidenciaVehiculo(
                id: 'f1',
                url: 'https://example.com/frontal.jpg',
                tipo: 'INICIAL',
                angulo: 'FRONTAL',
                etiqueta: 'Frontal',
                fechaHora: DateTime(2026, 12, 1, 10, 15),
              ),
            ],
            fotosEntrega: const [],
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: VehicleEvidenceButtonsSection(
                solicitudId: 'sol1',
                estadoSolicitud: 'EN_PROCESO',
                servicioService: fake,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ver fotos al inicio del servicio'), findsOneWidget);
        expect(find.text('Ver fotos al finalizar el servicio'), findsOneWidget);
        expect(
          find.text('Disponible cuando el conductor entregue el vehículo'),
          findsOneWidget,
        );

        final entregaBtn = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );
        expect(entregaBtn.onPressed, isNull);
      },
    );

    testWidgets(
      'Servicio finalizado: ambos botones habilitados y muestran fotos distintas de inicio y entrega',
      (tester) async {
        final fake = _FakeServicioService(
          EvidenciasServicio(
            servicioId: 'serv2',
            solicitudId: 'sol2',
            estadoSolicitud: 'COMPLETADO',
            estadoServicio: 'FINALIZADO',
            fotosInicio: [
              FotoEvidenciaVehiculo(
                id: 'i1',
                url: 'https://example.com/ini_front.jpg',
                tipo: 'INICIAL',
                angulo: 'FRONTAL',
                etiqueta: 'Frontal',
                fechaHora: DateTime(2026, 12, 1, 9, 0),
              ),
              FotoEvidenciaVehiculo(
                id: 'i2',
                url: 'https://example.com/ini_back.jpg',
                tipo: 'INICIAL',
                angulo: 'TRASERA',
                etiqueta: 'Trasera',
                fechaHora: DateTime(2026, 12, 1, 9, 1),
              ),
            ],
            fotosEntrega: [
              FotoEvidenciaVehiculo(
                id: 'e1',
                url: 'https://example.com/ent_left.jpg',
                tipo: 'ENTREGA',
                angulo: 'LATERAL_IZQUIERDA',
                etiqueta: 'Lateral izquierda',
                fechaHora: DateTime(2026, 12, 1, 10, 30),
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: VehicleEvidenceButtonsSection(
                solicitudId: 'sol2',
                estadoSolicitud: 'COMPLETADO',
                servicioService: fake,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Disponible cuando el conductor entregue el vehículo'),
          findsNothing,
        );

        // Abrir galería de inicio
        await tester.tap(find.text('Ver fotos al inicio del servicio'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Fotos al inicio del servicio'), findsOneWidget);
        expect(find.text('Frontal'), findsOneWidget);
        expect(find.text('Trasera'), findsOneWidget);
        expect(find.text('Lateral izquierda'), findsNothing);

        await tester.tap(find.text('Cerrar'));
        await tester.pumpAndSettle();

        // Abrir galería de entrega
        await tester.tap(find.text('Ver fotos al finalizar el servicio'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Fotos al finalizar el servicio'), findsOneWidget);
        expect(find.text('Lateral izquierda'), findsOneWidget);
        expect(find.text('Frontal'), findsNothing);
      },
    );
  });

  group('Tarea 3 — Cambios de ruta y motivo del conductor (Cliente)', () {
    testWidgets(
      'Muestra tipo de novedad, motivo escrito, dirección anterior y nueva dirección',
      (tester) async {
        final sol = Solicitud(
          id: 'sol3',
          origen: 'Calle 10 # 43A-30, Medellín',
          destino: 'Carrera 43A # 1-50, Medellín',
          destinoInicial: 'Calle 50 # 51-20, Medellín',
          estado: 'COMPLETADO',
        );
        final novs = [
          Novedad(
            id: 'nov1',
            tipo: 'VIAL',
            titulo: 'Tráfico pesado o congestión (Cambio a: Carrera 43A # 1-50, Medellín)',
            descripcion:
                'Cierre total por obra vial en la Avenida Oriental, se toma desvío por El Poblado.\n[NUEVA DIRECCIÓN / DESTINO]: Carrera 43A # 1-50, Medellín',
            rutaInicial: {'destino': 'Calle 50 # 51-20, Medellín'},
            rutaNueva: {'destino': 'Carrera 43A # 1-50, Medellín'},
            createdAt: DateTime(2026, 12, 2, 14, 20),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RouteChangesSection(
                  solicitud: sol,
                  novedadService: _FakeNovedadService(novs),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CAMBIOS DE RUTA'), findsOneWidget);
        expect(find.text('Ver motivo y detalle'), findsOneWidget);

        await tester.tap(find.text('Ver motivo y detalle'));
        await tester.pumpAndSettle();

        expect(find.text('Detalle del cambio de ruta'), findsOneWidget);
        expect(find.text('Incidente vial'), findsWidgets);
        expect(
          find.text(
            'Cierre total por obra vial en la Avenida Oriental, se toma desvío por El Poblado.',
          ),
          findsWidgets,
        );
        expect(find.text('Calle 50 # 51-20, Medellín'), findsOneWidget);
        expect(find.text('Carrera 43A # 1-50, Medellín'), findsOneWidget);
      },
    );

    test('Fallback cuando el conductor no registró un motivo', () {
      const detalle = CambioRutaDetalle(
        tipoNovedad: 'CAMBIO_RUTA',
        motivo: '   ',
        direccionAnterior: 'Calle 10 # 20-30',
        nuevaDireccion: 'Carrera 43A # 1-50',
      );
      expect(detalle.motivoVisible, 'El conductor no registró un motivo');
    });
  });
}
