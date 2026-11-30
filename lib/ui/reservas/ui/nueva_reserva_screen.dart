import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/view_models/nueva_reserva_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({super.key, this.espacioIdInicial});

  final String? espacioIdInicial;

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
        const SnackBar(content: Text('Reserva sellada correctamente.')),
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
                      _CabeceraNuevaReserva(
                        onVolver: () => context.go(RutasApp.espacios),
                      ),
                      const SizedBox(height: 22),
                      _BloqueEspacioTipado(
                        espacios: _viewModel.espacios,
                        seleccionado: seleccionado,
                        tarifaHoraTexto:
                            '${_viewModel.formatearEurosDesdeCentimos(_viewModel.tarifaHoraCentimos)} / h',
                        onSeleccionar: _viewModel.seleccionarEspacio,
                      ),
                      const SizedBox(height: 16),
                      _BloqueFechaYTurno(
                        fechaInicioTexto: _viewModel.fechaFormateada,
                        fechaFinTexto: _viewModel.fechaFinFormateada,
                        cantidadDias: _viewModel.cantidadDias,
                        diaCompleto: _viewModel.diaCompleto,
                        franjas: NuevaReservaViewModel.franjasHorarias,
                        franjaSeleccionada: _viewModel.franjaSeleccionada,
                        onElegirFecha: _elegirFecha,
                        onCambiarDias: _viewModel.cambiarCantidadDias,
                        onAlternarDiaCompleto: _viewModel.alternarDiaCompleto,
                        onSeleccionarFranja: _viewModel.seleccionarFranja,
                      ),
                      const SizedBox(height: 16),
                      _BloqueAsistentesYActividad(
                        asistentes: _viewModel.asistentes,
                        actividadController: _actividadController,
                        onRestar: () => _viewModel.cambiarAsistentes(-1),
                        onSumar: () => _viewModel.cambiarAsistentes(1),
                        onCambiarActividad: _viewModel.cambiarActividad,
                      ),
                      const SizedBox(height: 16),
                      _BloqueServiciosExtra(
                        servicios: NuevaReservaViewModel.serviciosDisponibles,
                        seleccionadosIds: _viewModel.serviciosSeleccionadosIds,
                        precioServicioTexto: (s) =>
                            _viewModel.formatearEurosDesdeCentimos(
                              _viewModel.costeServicioCentimos(s),
                            ),
                        onAlternar: _viewModel.alternarServicio,
                      ),
                      const SizedBox(height: 16),
                      _BloqueResumenPrecio(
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
                      _BotonSellarReserva(
                        cargando: _viewModel.guardando,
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

class _BloqueEspacioTipado extends StatelessWidget {
  const _BloqueEspacioTipado({
    required this.espacios,
    required this.seleccionado,
    required this.tarifaHoraTexto,
    required this.onSeleccionar,
  });

  final List<EspacioDto> espacios;
  final EspacioDto? seleccionado;
  final String tarifaHoraTexto;
  final ValueChanged<EspacioDto?> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: true,
                tamano: 15,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ESPACIO',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.textoSecundario,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Text(
                tarifaHoraTexto,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (espacios.isEmpty)
            const Text(
              'No hay espacios disponibles.',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
              ),
            )
          else
            DropdownButtonFormField<EspacioDto>(
              isExpanded: true,
              dropdownColor: TemaApp.superficie,
              iconEnabledColor: TemaApp.ambar,
              style: const TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.tinta,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: TemaApp.fondoOscuro,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: TemaApp.borde),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: TemaApp.ambar,
                    width: 1.4,
                  ),
                ),
              ),
              items: espacios
                  .map(
                    (EspacioDto espacio) => DropdownMenuItem<EspacioDto>(
                      value: espacio,
                      child: Text(
                        espacio.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onSeleccionar,
            ),
        ],
      ),
    );
  }
}

class _BloqueAsistentesYActividad extends StatelessWidget {
  const _BloqueAsistentesYActividad({
    required this.asistentes,
    required this.actividadController,
    required this.onRestar,
    required this.onSumar,
    required this.onCambiarActividad,
  });

  final int asistentes;
  final TextEditingController actividadController;
  final VoidCallback onRestar;
  final VoidCallback onSumar;
  final ValueChanged<String> onCambiarActividad;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.ambar,
                esTiwaz: true,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'PERSONAS Y ACTIVIDAD',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Número de personas',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _BotonPasoNumero(icon: Icons.remove, onTap: onRestar),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$asistentes',
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _BotonPasoNumero(icon: Icons.add, onTap: onSumar),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: actividadController,
            onChanged: onCambiarActividad,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Actividad (ej. Reunión de clan, ensayo...)',
              hintStyle: const TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
                fontSize: 13,
              ),
              filled: true,
              fillColor: TemaApp.fondoOscuro,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: TemaApp.borde),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: TemaApp.ambar, width: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonPasoNumero extends StatelessWidget {
  const _BotonPasoNumero({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TemaApp.fondoOscuro,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: TemaApp.borde),
          ),
          child: Icon(icon, color: TemaApp.ambar, size: 18),
        ),
      ),
    );
  }
}

class _BloqueServiciosExtra extends StatelessWidget {
  const _BloqueServiciosExtra({
    required this.servicios,
    required this.seleccionadosIds,
    required this.precioServicioTexto,
    required this.onAlternar,
  });

  final List<ServicioExtraOpcion> servicios;
  final Set<String> seleccionadosIds;
  final String Function(ServicioExtraOpcion) precioServicioTexto;
  final ValueChanged<String> onAlternar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: false,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'SERVICIOS EXTRA',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...servicios.map((servicio) {
            final bool marcada = seleccionadosIds.contains(servicio.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: marcada ? TemaApp.fondoOscuro : TemaApp.superficie,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onAlternar(servicio.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: marcada ? TemaApp.ambar : TemaApp.borde,
                        width: marcada ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          marcada
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: marcada
                              ? TemaApp.ambar
                              : TemaApp.textoSecundario,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            servicio.nombre,
                            style: TextStyle(
                              fontFamily: TemaApp.fuente,
                              color: marcada ? TemaApp.tinta : TemaApp.tinta,
                              fontSize: 13,
                              fontWeight: marcada
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          precioServicioTexto(servicio),
                          style: const TextStyle(
                            fontFamily: TemaApp.fuente,
                            color: TemaApp.ambar,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BloqueResumenPrecio extends StatelessWidget {
  const _BloqueResumenPrecio({
    required this.horas,
    required this.asistentes,
    required this.subtotalEspacio,
    required this.subtotalServicios,
    required this.total,
  });

  final int horas;
  final int asistentes;
  final String subtotalEspacio;
  final String subtotalServicios;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'RESUMEN DE COSTE',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          _FilaResumen(etiqueta: 'Espacio ($horas h)', valor: subtotalEspacio),
          const SizedBox(height: 6),
          _FilaResumen(
            etiqueta: 'Servicios extra ($asistentes pers.)',
            valor: subtotalServicios,
          ),
          const Divider(color: TemaApp.borde, height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'TOTAL',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                total,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  const _FilaResumen({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            etiqueta,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontFamily: TemaApp.fuente,
            color: TemaApp.tinta,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CabeceraNuevaReserva extends StatelessWidget {
  const _CabeceraNuevaReserva({required this.onVolver});

  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: TemaApp.superficie,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onVolver,
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: TemaApp.borde),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: TemaApp.tinta,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const InsigniaRunicaEspacio(
          color: TemaApp.ambar,
          esTiwaz: true,
          tamano: 22,
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NUEVA RESERVA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.tinta,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                'Selecciona espacio, fecha y turno',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const AvatarUsuarioRunico(),
      ],
    );
  }
}

class _BloqueEspacio extends StatelessWidget {
  const _BloqueEspacio({
    required this.espacios,
    required this.seleccionado,
    required this.nombreEspacio,
    required this.precioEspacio,
    required this.onSeleccionar,
  });

  final List<EspacioDto> espacios;
  final EspacioDto? seleccionado;
  final String Function(EspacioDto) nombreEspacio;
  final String Function(EspacioDto) precioEspacio;
  final ValueChanged<EspacioDto> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: true,
                tamano: 15,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ESPACIO',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.textoSecundario,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              if (seleccionado != null)
                Text(
                  precioEspacio(seleccionado!),
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (espacios.isEmpty)
            const Text(
              'No hay espacios disponibles.',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
              ),
            )
          else
            DropdownButtonFormField<EspacioDto>(
              initialValue: seleccionado,
              isExpanded: true,
              dropdownColor: TemaApp.superficie,
              iconEnabledColor: TemaApp.ambar,
              style: const TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.tinta,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: TemaApp.fondoOscuro,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: TemaApp.borde),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: TemaApp.ambar,
                    width: 1.4,
                  ),
                ),
              ),
              items: espacios
                  .map(
                    (EspacioDto espacio) => DropdownMenuItem<EspacioDto>(
                      value: espacio,
                      child: Text(
                        nombreEspacio(espacio),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (EspacioDto? valor) {
                if (valor != null) onSeleccionar(valor);
              },
            ),
        ],
      ),
    );
  }
}

class _BloqueFechaYTurno extends StatelessWidget {
  const _BloqueFechaYTurno({
    required this.fechaInicioTexto,
    required this.fechaFinTexto,
    required this.cantidadDias,
    required this.diaCompleto,
    required this.franjas,
    required this.franjaSeleccionada,
    required this.onElegirFecha,
    required this.onCambiarDias,
    required this.onAlternarDiaCompleto,
    required this.onSeleccionarFranja,
  });

  final String fechaInicioTexto;
  final String fechaFinTexto;
  final int cantidadDias;
  final bool diaCompleto;
  final List<String> franjas;
  final String franjaSeleccionada;
  final VoidCallback onElegirFecha;
  final ValueChanged<int> onCambiarDias;
  final ValueChanged<bool> onAlternarDiaCompleto;
  final ValueChanged<String> onSeleccionarFranja;

  @override
  Widget build(BuildContext context) {
    final String etiquetaFecha = cantidadDias > 1
        ? '$fechaInicioTexto  →  $fechaFinTexto'
        : fechaInicioTexto;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.ambar,
                esTiwaz: false,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'CALENDARIO Y DURACIÓN',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Material(
            color: TemaApp.fondoOscuro,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onElegirFecha,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TemaApp.borde),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: TemaApp.ambar,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        etiquetaFecha,
                        style: const TextStyle(
                          fontFamily: TemaApp.fuente,
                          color: TemaApp.tinta,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Text(
                      'Calendario',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Número de días',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _BotonPasoNumero(
                icon: Icons.remove,
                onTap: () => onCambiarDias(-1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$cantidadDias ${cantidadDias == 1 ? 'día' : 'días'}',
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _BotonPasoNumero(icon: Icons.add, onTap: () => onCambiarDias(1)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Día completo',
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: diaCompleto,
                activeThumbColor: TemaApp.ambar,
                activeTrackColor: TemaApp.fondoOscuro,
                onChanged: onAlternarDiaCompleto,
              ),
            ],
          ),
          if (!diaCompleto) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: franjas.map((franja) {
                final bool activa = franja == franjaSeleccionada;
                final Color bordeColor = activa ? TemaApp.ambar : TemaApp.borde;
                return Material(
                  color: activa ? TemaApp.fondoOscuro : TemaApp.superficie,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSeleccionarFranja(franja),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: bordeColor,
                          width: activa ? 1.4 : 1.0,
                        ),
                      ),
                      child: Text(
                        franja,
                        style: TextStyle(
                          fontFamily: TemaApp.fuente,
                          color: activa ? TemaApp.ambar : TemaApp.tinta,
                          fontSize: 13,
                          fontWeight: activa
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _BotonSellarReserva extends StatelessWidget {
  const _BotonSellarReserva({required this.cargando, required this.onPressed});

  final bool cargando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: cargando ? null : onPressed,
          splashColor: TemaApp.ambar.withValues(alpha: 0.2),
          highlightColor: TemaApp.ambar.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: TemaApp.ambar.withValues(alpha: 0.85),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: TemaApp.ambar.withValues(alpha: 0.14),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Center(
              child: cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: TemaApp.ambar,
                      ),
                    )
                  : const Text(
                      'Confirmar reserva',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
