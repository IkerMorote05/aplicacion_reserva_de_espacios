import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/bloque_asistentes_y_actividad.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/bloque_espacio_reserva.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/bloque_fecha_y_turno_reserva.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/bloque_resumen_precio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/bloque_servicios_extra.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_sellar_reserva.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/cabecera_nueva_reserva.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/view_models/nueva_reserva_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    this.espacioIdInicial,
    this.reservaIdInicial,
  });

  final String? espacioIdInicial;
  final String? reservaIdInicial;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  late final NuevaReservaViewModel _viewModel;
  late final TextEditingController _actividadController;

  @override
  void initState() {
    super.initState();
    _viewModel = NuevaReservaViewModel(
      espacioIdInicial: widget.espacioIdInicial,
      reservaIdInicial: widget.reservaIdInicial,
    );
    _actividadController = TextEditingController(text: _viewModel.actividad);
  }

  @override
  void dispose() {
    _actividadController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final DateTime hoy = DateTime.now();
    final DateTime fechaInicial = _viewModel.fechaSeleccionada.isBefore(hoy)
        ? hoy.add(const Duration(days: 1))
        : _viewModel.fechaSeleccionada;

    final DateTime? elegida = await showDatePicker(
      context: context,
      initialDate: fechaInicial,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: TemaApp.ambar,
              onPrimary: TemaApp.fondoOscuro,
              surface: TemaApp.superficie,
              onSurface: TemaApp.tinta,
            ),
          ),
          child: child!,
        );
      },
    );

    if (elegida != null) {
      _viewModel.seleccionarFecha(elegida);
    }
  }

  Future<void> _confirmarReserva() async {
    final bool creada = await _viewModel.crearReserva();
    if (!mounted) return;

    if (creada) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.esEdicion
                ? 'Cambios guardados correctamente.'
                : 'Reserva sellada correctamente.',
          ),
        ),
      );
      context.go(RutasApp.reservas);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final EspacioDto? seleccionado = _viewModel.espacioSeleccionado;

        return Scaffold(
          backgroundColor: TemaApp.fondoOscuro,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CabeceraNuevaReserva(
                        onVolver: () => context.go(RutasApp.espacios),
                        esEdicion: _viewModel.esEdicion,
                      ),
                      const SizedBox(height: 22),
                      BloqueEspacioReserva(
                        espacios: _viewModel.espacios,
                        seleccionado: seleccionado,
                        tarifaHoraTexto:
                            '${_viewModel.formatearEurosDesdeCentimos(_viewModel.tarifaHoraCentimos)} / h',
                        onSeleccionar: _viewModel.seleccionarEspacio,
                      ),
                      const SizedBox(height: 16),
                      BloqueFechaYTurnoReserva(
                        fechaInicioTexto: _viewModel.fechaFormateada,
                        fechaFinTexto: _viewModel.fechaFinFormateada,
                        cantidadDias: _viewModel.cantidadDias,
                        diaCompleto: _viewModel.diaCompleto,
                        franjas: _viewModel.franjasDisponibles,
                        franjaSeleccionada: _viewModel.franjaSeleccionada,
                        onElegirFecha: _elegirFecha,
                        onCambiarDias: _viewModel.cambiarCantidadDias,
                        onAlternarDiaCompleto: _viewModel.alternarDiaCompleto,
                        onSeleccionarFranja: _viewModel.seleccionarFranja,
                        motivoDisponibilidad: _viewModel.motivoDisponibilidad,
                      ),
                      const SizedBox(height: 16),
                      BloqueAsistentesYActividad(
                        asistentes: _viewModel.asistentes,
                        actividadController: _actividadController,
                        onRestar: () => _viewModel.cambiarAsistentes(-1),
                        onSumar: () => _viewModel.cambiarAsistentes(1),
                        onCambiarActividad: _viewModel.cambiarActividad,
                      ),
                      if (_viewModel.serviciosDisponibles.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        BloqueServiciosExtra(
                          servicios: _viewModel.serviciosDisponibles
                              .map(
                                (servicio) => ServicioExtraVisual(
                                  id: servicio.id,
                                  nombre: servicio.nombre,
                                  precio: _viewModel
                                      .formatearEurosDesdeCentimos(
                                        _viewModel.costeServicioCentimos(
                                          servicio,
                                        ),
                                      ),
                                ),
                              )
                              .toList(),
                          seleccionadosIds:
                              _viewModel.serviciosSeleccionadosIds,
                          onAlternar: _viewModel.alternarServicio,
                        ),
                      ],
                      const SizedBox(height: 16),
                      BloqueResumenPrecio(
                        horas: _viewModel.horasTramo,
                        asistentes: _viewModel.asistentes,
                        subtotalEspacio: _viewModel.formatearEurosDesdeCentimos(
                          _viewModel.subtotalEspacioCentimos,
                        ),
                        subtotalServicios: _viewModel
                            .formatearEurosDesdeCentimos(
                              _viewModel.subtotalServiciosCentimos,
                            ),
                        total: _viewModel.formatearEurosDesdeCentimos(
                          _viewModel.precioTotalCentimos,
                        ),
                      ),
                      if (_viewModel.error != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _viewModel.error!,
                          style: const TextStyle(
                            fontFamily: TemaApp.fuente,
                            color: TemaApp.ambar,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      BotonSellarReserva(
                        cargando: _viewModel.guardando,
                        habilitado: _viewModel.puedeConfirmar,
                        etiqueta: _viewModel.esEdicion
                            ? 'Guardar cambios'
                            : 'Confirmar reserva',
                        onPressed: _confirmarReserva,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
