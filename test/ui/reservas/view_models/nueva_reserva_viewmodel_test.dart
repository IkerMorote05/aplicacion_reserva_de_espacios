import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/data/models/contacto_local_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/disponibilidad_dia_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/franja_disponibilidad_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/reserva_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/servicio_extra_dto.dart';
import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/view_models/nueva_reserva_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fechaPrueba = DateTime(2030, 3, 10);

  EspacioDto crearEspacio({
    String id = 'e-test',
    List<ServicioExtraDto> servicios = const [],
  }) => EspacioDto(
    id: id,
    nombre: 'Sala Test',
    descripcion: '',
    ubicacion: '',
    horario: '',
    condicionesUso: '',
    imagenAsset: '',
    moneda: 'EUR',
    aforo: 10,
    precioHoraCentimos: 3750,
    actividades: const [],
    equipamiento: const [],
    contacto: const ContactoLocalDto(
      id: 'c-test',
      nombre: 'Contacto',
      telefono: '',
      correo: '',
    ),
    imagenesAssets: const [],
    serviciosDisponibles: servicios,
  );

  ReservaDto crearReserva({
    String id = 'r-test',
    String espacioId = 'e-test',
    String inicio = '2030-03-10T09:00:00',
    String fin = '2030-03-10T11:00:00',
    CodigoEstado estado = CodigoEstado.CONF,
  }) => ReservaDto(
    id: id,
    espacioId: espacioId,
    usuarioId: 'u-test',
    actividad: 'Reunión',
    inicioIso: inicio,
    finIso: fin,
    asistentes: 2,
    codigoEstado: estado,
    tarifaHoraCentimos: 3750,
    precioTotalCentimos: 7500,
    serviciosContratados: const [],
    moneda: 'EUR',
  );

  SesionController sesionActiva() {
    final sesion = SesionController();
    sesion.iniciarSesion(
      const Usuario(
        id: 'u-test',
        nombre: 'Usuario Test',
        correo: 'test@example.com',
        contrasena: '123456',
        sexo: "",
      ),
    );
    return sesion;
  }

  test('crearReserva agrega la reserva a la lista demo', () async {
    final viewModel = NuevaReservaViewModel(
      sesion: sesionActiva(),
      disponibilidadInicial: const [],
    );
    final longitudInicial = reservasDemo.length;

    final creada = await viewModel.crearReserva();

    expect(creada, isTrue);
    expect(viewModel.error, isNull);
    expect(reservasDemo.length, longitudInicial + 1);
    expect(reservasDemo.last.usuarioId, 'u-test');

    reservasDemo.removeLast();
  });

  test('usa el precio real del espacio seleccionado', () {
    final viewModel = NuevaReservaViewModel(
      sesion: SesionController(),
      espaciosDisponibles: [crearEspacio()],
      disponibilidadInicial: const [],
    );

    expect(viewModel.tarifaHoraCentimos, 3750);
  });

  test('bloquea un turno solapado y muestra qué reserva lo ocupa', () async {
    final reservas = [
      crearReserva(inicio: '2030-03-10T10:00:00', fin: '2030-03-10T12:00:00'),
    ];
    final viewModel = NuevaReservaViewModel(
      sesion: sesionActiva(),
      espaciosDisponibles: [crearEspacio()],
      reservasDisponibles: reservas,
      disponibilidadInicial: const [],
    );
    viewModel.seleccionarFecha(fechaPrueba);

    expect(viewModel.puedeConfirmar, isFalse);
    expect(viewModel.motivoDisponibilidad, contains('Reunión'));
    expect(await viewModel.crearReserva(), isFalse);
    expect(reservas, hasLength(1));
  });

  test('permite reservar inmediatamente después de una franja ocupada', () {
    final viewModel = NuevaReservaViewModel(
      espaciosDisponibles: [crearEspacio()],
      reservasDisponibles: [
        crearReserva(inicio: '2030-03-10T09:00:00', fin: '2030-03-10T11:00:00'),
      ],
      disponibilidadInicial: const [],
    );
    viewModel.seleccionarFecha(fechaPrueba);
    viewModel.seleccionarFranja('11:00 - 13:00');

    expect(viewModel.puedeConfirmar, isTrue);
    expect(viewModel.motivoDisponibilidad, isNull);
  });

  test('muestra el motivo de una franja bloqueada en disponibilidad', () {
    final viewModel = NuevaReservaViewModel(
      espaciosDisponibles: [crearEspacio()],
      reservasDisponibles: const [],
      disponibilidadInicial: [
        DisponibilidadDiaDto(
          espacioId: 'e-test',
          fecha: fechaPrueba,
          franja: [
            FranjaDisponibilidadDto(
              inicioIso: '2030-03-10T10:00:00',
              finIso: '2030-03-10T12:00:00',
              disponible: false,
            ),
          ],
        ),
      ],
    );
    viewModel.seleccionarFecha(fechaPrueba);

    expect(viewModel.puedeConfirmar, isFalse);
    expect(viewModel.motivoDisponibilidad, contains('calendario del espacio'));
  });

  test('editar reemplaza la reserva existente en vez de duplicarla', () async {
    final reservas = [
      crearReserva(inicio: '2030-03-10T09:00:00', fin: '2030-03-10T11:00:00'),
    ];
    final viewModel = NuevaReservaViewModel(
      sesion: sesionActiva(),
      espaciosDisponibles: [crearEspacio()],
      reservasDisponibles: reservas,
      disponibilidadInicial: const [],
      reservaIdInicial: 'r-test',
    );
    viewModel.cambiarActividad('Taller actualizado');

    expect(viewModel.esEdicion, isTrue);
    expect(await viewModel.crearReserva(), isTrue);
    expect(reservas, hasLength(1));
    expect(reservas.single.id, 'r-test');
    expect(reservas.single.actividad, 'Taller actualizado');
  });

  test(
    'solo ofrece y guarda servicios del espacio seleccionado por ID',
    () async {
      const limpiezaSalaA = ServicioExtraDto(
        id: 'limpieza-a',
        nombre: 'Limpieza Sala A',
        descripcion: '',
        precioCentimos: 1200,
      );
      const cafeSalaB = ServicioExtraDto(
        id: 'cafe-b',
        nombre: 'Café Sala B',
        descripcion: '',
        precioCentimos: 800,
      );
      final salaA = crearEspacio(servicios: [limpiezaSalaA]);
      final salaB = crearEspacio(id: 'e-b', servicios: [cafeSalaB]);
      final reservas = <ReservaDto>[];
      final viewModel = NuevaReservaViewModel(
        sesion: sesionActiva(),
        espaciosDisponibles: [salaA, salaB],
        reservasDisponibles: reservas,
        disponibilidadInicial: const [],
      );

      expect(viewModel.serviciosDisponibles.map((servicio) => servicio.id), [
        'limpieza-a',
      ]);
      viewModel.alternarServicio('srv-proyector');
      expect(viewModel.serviciosSeleccionadosIds, isEmpty);

      viewModel.alternarServicio(limpiezaSalaA.id);
      expect(viewModel.subtotalServiciosCentimos, 1200);
      viewModel.seleccionarEspacio(salaB);
      expect(viewModel.serviciosDisponibles.map((servicio) => servicio.id), [
        'cafe-b',
      ]);
      expect(viewModel.serviciosSeleccionadosIds, isEmpty);

      viewModel.alternarServicio(cafeSalaB.id);
      expect(await viewModel.crearReserva(), isTrue);
      expect(
        reservas.single.serviciosContratados.map(
          (servicio) => servicio.servicioId,
        ),
        ['cafe-b'],
      );
    },
  );

  test('un espacio sin servicios no acepta servicios extra', () {
    final viewModel = NuevaReservaViewModel(
      espaciosDisponibles: [crearEspacio()],
      disponibilidadInicial: const [],
    );
    viewModel.alternarServicio('srv-proyector');

    expect(viewModel.serviciosDisponibles, isEmpty);
    expect(viewModel.serviciosSeleccionadosIds, isEmpty);
    expect(viewModel.subtotalServiciosCentimos, 0);
  });
}
