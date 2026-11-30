import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/reserva_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/servicio_contratado_dto.dart';
import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

class ServicioExtraOpcion {
  const ServicioExtraOpcion({
    required this.id,
    required this.nombre,
    required this.precioCentimos,
    this.porPersona = false,
  });

  final String id;
  final String nombre;
  final int precioCentimos;
  final bool porPersona;
}

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    SesionController? sesion,
    List<EspacioDto>? espaciosDisponibles,
    String? espacioIdInicial,
  }) : _sesion = sesion ?? sesionController,
       _espacios = List<EspacioDto>.from(espaciosDisponibles ?? espaciosDemo) {
    _sesion.addListener(_onSesionCambiada);
    _seleccionarEspacioInicial(espacioIdInicial);
  }

  final SesionController _sesion;
  final List<EspacioDto> _espacios;

  static const List<String> franjasHorarias = [
    '09:00 - 11:00',
    '11:00 - 13:00',
    '16:00 - 18:00',
    '18:00 - 20:00',
  ];

  static const List<ServicioExtraOpcion> serviciosDisponibles = [
    ServicioExtraOpcion(
      id: 'srv-proyector',
      nombre: 'Proyector rúnico y audio',
      precioCentimos: 1500,
    ),
    ServicioExtraOpcion(
      id: 'srv-pizarra',
      nombre: 'Pizarra y material de taller',
      precioCentimos: 900,
    ),
    ServicioExtraOpcion(
      id: 'srv-bebidas',
      nombre: 'Hidromiel y infusiones / persona',
      precioCentimos: 450,
      porPersona: true,
    ),
  ];

  EspacioDto? _espacioSeleccionado;
  DateTime _fechaSeleccionada = DateTime.now().add(const Duration(days: 1));
  String _franjaSeleccionada = franjasHorarias.first;
  int _asistentes = 2;
  String _actividad = '';
  final Set<String> _serviciosSeleccionadosIds = <String>{};
  String? _error;
  bool _guardando = false;

  List<EspacioDto> get espacios => List.unmodifiable(_espacios);
  EspacioDto? get espacioSeleccionado => _espacioSeleccionado;
  DateTime get fechaSeleccionada => _fechaSeleccionada;
  String get franjaSeleccionada => _franjaSeleccionada;
  int get asistentes => _asistentes;
  String get actividad => _actividad;
  Set<String> get serviciosSeleccionadosIds =>
      Set<String>.unmodifiable(_serviciosSeleccionadosIds);
  String? get error => _error;
  bool get guardando => _guardando;
  bool get estaLogueado => _sesion.estaLogueado;
  String? get usuarioId => _sesion.usuarioId;

  String get fechaFormateada {
    final String dia = _fechaSeleccionada.day.toString().padLeft(2, '0');
    final String mes = _fechaSeleccionada.month.toString().padLeft(2, '0');
    final String anio = _fechaSeleccionada.year.toString();
    return '$dia/$mes/$anio';
  }

  int get horasTramo => horasTotales;

  int get subtotalEspacioCentimos {
    return tarifaHoraCentimos * horasTotales;
  }

  int get tarifaHoraCentimos {
    return _leerTarifaHoraCentimos(_espacioSeleccionado);
  }

  int costeServicioCentimos(ServicioExtraOpcion servicio) {
    if (servicio.porPersona) {
      return servicio.precioCentimos * _asistentes;
    }
    return servicio.precioCentimos;
  }

  int get subtotalServiciosCentimos {
    int total = 0;
    for (final servicio in serviciosDisponibles) {
      if (_serviciosSeleccionadosIds.contains(servicio.id)) {
        total += costeServicioCentimos(servicio);
      }
    }
    return total;
  }

  int get precioTotalCentimos {
    return subtotalEspacioCentimos + subtotalServiciosCentimos;
  }

  String formatearEurosDesdeCentimos(int centimos) {
    final double euros = centimos / 100.0;
    return '${euros.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  void _seleccionarEspacioInicial(String? espacioIdInicial) {
    if (_espacios.isEmpty) {
      _espacioSeleccionado = null;
      return;
    }

    final String buscado = (espacioIdInicial ?? '').trim();
    if (buscado.isNotEmpty) {
      for (final EspacioDto espacio in _espacios) {
        if (espacio.id.trim() == buscado) {
          _espacioSeleccionado = espacio;
          return;
        }
      }
    }

    _espacioSeleccionado = _espacios.first;
  }

  void seleccionarEspacio(EspacioDto? espacio) {
    if (espacio == null) return;
    _espacioSeleccionado = espacio;
    _error = null;
    notifyListeners();
  }

  void seleccionarFecha(DateTime fecha) {
    _fechaSeleccionada = fecha;
    _error = null;
    notifyListeners();
  }

  void seleccionarFranja(String franja) {
    _franjaSeleccionada = franja;
    _error = null;
    notifyListeners();
  }

  void cambiarAsistentes(int delta) {
    final int nuevoValor = (_asistentes + delta).clamp(1, 50);
    if (nuevoValor == _asistentes) return;
    _asistentes = nuevoValor;
    _error = null;
    notifyListeners();
  }

  void cambiarActividad(String texto) {
    _actividad = texto;
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  void alternarServicio(String servicioId) {
    if (_serviciosSeleccionadosIds.contains(servicioId)) {
      _serviciosSeleccionadosIds.remove(servicioId);
    } else {
      _serviciosSeleccionadosIds.add(servicioId);
    }
    _error = null;
    notifyListeners();
  }

  Future<bool> crearReserva() async {
    if (!estaLogueado || usuarioId == null || usuarioId!.trim().isEmpty) {
      _error = 'Necesitas una cuenta activa para crear una reserva.';
      notifyListeners();
      return false;
    }

    final EspacioDto? espacio = _espacioSeleccionado;
    if (espacio == null) {
      _error = 'Selecciona un espacio antes de confirmar.';
      notifyListeners();
      return false;
    }

    _guardando = true;
    _error = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final ({String inicioIso, String finIso, int horas}) tramo =
          _calcularTramoIso(_fechaSeleccionada, _franjaSeleccionada);

      final List<ServicioContratadoDto> contratados = serviciosDisponibles
          .where((s) => _serviciosSeleccionadosIds.contains(s.id))
          .map(
            (s) => _construirServicioContratadoDto(
              servicio: s,
              importeCentimos: costeServicioCentimos(s),
            ),
          )
          .toList();

      final String actividadFinal = _actividad.trim().isNotEmpty
          ? _actividad.trim()
          : 'Reserva en ${espacio.nombre}';

      final ReservaDto nuevaReserva = ReservaDto(
        id: 'res-${DateTime.now().millisecondsSinceEpoch}',
        espacioId: espacio.id,
        usuarioId: usuarioId!,
        actividad: actividadFinal,
        inicioIso: tramo.inicioIso,
        finIso: tramo.finIso,
        asistentes: _asistentes,
        codigoEstado: CodigoEstado.CONF,
        tarifaHoraCentimos: tarifaHoraCentimos,
        precioTotalCentimos: precioTotalCentimos,
        serviciosContratados: contratados,
        moneda: 'EUR',
      );

      reservasDemo.insert(0, nuevaReserva);
      return true;
    } catch (_) {
      _error = 'No se pudo registrar la reserva. Inténtalo de nuevo.';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }

  bool _diaCompleto = false;
  int _cantidadDias = 1;

  bool get diaCompleto => _diaCompleto;
  int get cantidadDias => _cantidadDias;

  String get fechaFinFormateada {
    final DateTime fin = _fechaFinCalendario;
    final String dia = fin.day.toString().padLeft(2, '0');
    final String mes = fin.month.toString().padLeft(2, '0');
    final String anio = fin.year.toString();
    return '$dia/$mes/$anio';
  }

  DateTime get _fechaFinCalendario {
    final int diasExtra = (_cantidadDias - 1).clamp(0, 365);
    return _fechaSeleccionada.add(Duration(days: diasExtra));
  }

  // Si es día completo, por ejemplo 8 horas por día (09:00 - 17:00);
  // si es turno, las horas de la franja elegida.
  int get horasPorDia =>
      _diaCompleto ? 8 : _calcularTramoHorasEnDia(_franjaSeleccionada);

  int get horasTotales {
    return horasPorDia * _cantidadDias;
  }

  ({String inicioIso, String finIso, int horas}) _calcularTramoReserva() {
    final DateTime diaInicio = _fechaSeleccionada;
    final DateTime diaFin = _fechaFinCalendario;

    if (_diaCompleto) {
      final DateTime inicio = DateTime(
        diaInicio.year,
        diaInicio.month,
        diaInicio.day,
        9,
        0,
      );
      final DateTime fin = DateTime(
        diaFin.year,
        diaFin.month,
        diaFin.day,
        20,
        0,
      );
      return (
        inicioIso: inicio.toIso8601String(),
        finIso: fin.toIso8601String(),
        horas: horasTotales,
      );
    }

    final List<String> partes = _franjaSeleccionada.split('-');
    final ({int hora, int minuto}) inicioHm = _parsearHora(
      partes.isNotEmpty ? partes[0] : '09:00',
      porDefectoHora: 9,
    );
    final ({int hora, int minuto}) finHm = _parsearHora(
      partes.length > 1 ? partes[1] : '11:00',
      porDefectoHora: inicioHm.hora + 2,
    );

    final DateTime inicio = DateTime(
      diaInicio.year,
      diaInicio.month,
      diaInicio.day,
      inicioHm.hora,
      inicioHm.minuto,
    );
    DateTime fin = DateTime(
      diaFin.year,
      diaFin.month,
      diaFin.day,
      finHm.hora,
      finHm.minuto,
    );

    if (!fin.isAfter(inicio)) {
      fin = inicio.add(
        Duration(days: (_cantidadDias - 1).clamp(0, 365), hours: 2),
      );
    }

    return (
      inicioIso: inicio.toIso8601String(),
      finIso: fin.toIso8601String(),
      horas: horasTotales,
    );
  }

  int _calcularTramoHorasEnDia(String franja) {
    final List<String> partes = franja.split('-');
    final ({int hora, int minuto}) inicioHm = _parsearHora(
      partes.isNotEmpty ? partes[0] : '09:00',
      porDefectoHora: 9,
    );
    final ({int hora, int minuto}) finHm = _parsearHora(
      partes.length > 1 ? partes[1] : '11:00',
      porDefectoHora: inicioHm.hora + 2,
    );

    final int inicioMin = inicioHm.hora * 60 + inicioHm.minuto;
    int finMin = finHm.hora * 60 + finHm.minuto;
    if (finMin <= inicioMin) {
      finMin = inicioMin + 120;
    }
    return ((finMin - inicioMin) / 60).ceil().clamp(1, 24);
  }

  void alternarDiaCompleto(bool valor) {
    if (_diaCompleto == valor) return;
    _diaCompleto = valor;
    _error = null;
    notifyListeners();
  }

  void cambiarCantidadDias(int delta) {
    final int nuevoValor = (_cantidadDias + delta).clamp(1, 30);
    if (nuevoValor == _cantidadDias) return;
    _cantidadDias = nuevoValor;
    _error = null;
    notifyListeners();
  }

  ServicioContratadoDto _construirServicioContratadoDto({
    required ServicioExtraOpcion servicio,
    required int importeCentimos,
  }) {
    // Ajusta los parámetros a los del constructor real de tu ServicioContratadoDto
    return ServicioContratadoDto(
      servicioId: servicio.id,
      nombre: servicio.nombre,
      precioCentimos: importeCentimos,
    );
  }

  ({String inicioIso, String finIso, int horas}) _calcularTramoIso(
    DateTime fecha,
    String franja,
  ) {
    final List<String> partes = franja.split('-');
    final ({int hora, int minuto}) inicioHm = _parsearHora(
      partes.isNotEmpty ? partes[0] : '09:00',
      porDefectoHora: 9,
    );
    final ({int hora, int minuto}) finHm = _parsearHora(
      partes.length > 1 ? partes[1] : '11:00',
      porDefectoHora: inicioHm.hora + 2,
    );

    final DateTime inicio = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      inicioHm.hora,
      inicioHm.minuto,
    );
    DateTime fin = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      finHm.hora,
      finHm.minuto,
    );

    if (!fin.isAfter(inicio)) {
      fin = inicio.add(const Duration(hours: 2));
    }

    final int horas = fin.difference(inicio).inHours.clamp(1, 24);
    return (
      inicioIso: inicio.toIso8601String(),
      finIso: fin.toIso8601String(),
      horas: horas,
    );
  }

  ({int hora, int minuto}) _parsearHora(
    String raw, {
    required int porDefectoHora,
  }) {
    final List<String> trozos = raw.trim().split(':');
    final int? h = trozos.isNotEmpty ? int.tryParse(trozos[0].trim()) : null;
    final int? m = trozos.length > 1 ? int.tryParse(trozos[1].trim()) : null;

    if (h == null || h < 0 || h > 23) {
      return (hora: porDefectoHora.clamp(0, 23), minuto: 0);
    }
    return (hora: h, minuto: (m != null && m >= 0 && m <= 59) ? m : 0);
  }

  int _leerTarifaHoraCentimos(EspacioDto? espacio) {
    if (espacio == null) return 2000;
    try {
      final dynamic dyn = espacio;
      final dynamic valor = dyn.tarifaHoraCentimos ?? dyn.precioHoraCentimos;
      if (valor is int) return valor;
      if (valor != null) {
        final int? parsed = int.tryParse(valor.toString().trim());
        if (parsed != null) return parsed;
      }
    } catch (_) {}
    return 2000;
  }

  void _onSesionCambiada() {
    notifyListeners();
  }

  @override
  void dispose() {
    _sesion.removeListener(_onSesionCambiada);
    super.dispose();
  }
}
