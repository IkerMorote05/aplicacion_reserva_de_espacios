import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/disponibilidad_dia_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/reserva_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/servicio_extra_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/servicio_contratado_dto.dart';
import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    SesionController? sesion,
    List<EspacioDto>? espaciosDisponibles,
    List<ReservaDto>? reservasDisponibles,
    List<DisponibilidadDiaDto>? disponibilidadInicial,
    String? espacioIdInicial,
    String? reservaIdInicial,
  }) : _sesion = sesion ?? sesionController,
       _espacios = List<EspacioDto>.from(espaciosDisponibles ?? espaciosDemo),
       _reservas = reservasDisponibles ?? reservasDemo,
       _disponibilidad = disponibilidadInicial ?? disponibilidadDemo {
    _sesion.addListener(_onSesionCambiada);
    final String idReserva = (reservaIdInicial ?? '').trim();
    if (idReserva.isNotEmpty) {
      for (final ReservaDto reserva in _reservas) {
        if (reserva.id == idReserva) {
          _reservaEditando = reserva;
          break;
        }
      }
    }
    _seleccionarEspacioInicial(espacioIdInicial ?? _reservaEditando?.espacioId);
    if (_reservaEditando != null) {
      _cargarReservaParaEdicion(_reservaEditando!);
    }
  }

  final SesionController _sesion;
  final List<EspacioDto> _espacios;
  final List<ReservaDto> _reservas;
  final List<DisponibilidadDiaDto> _disponibilidad;

  static const List<String> franjasHorarias = [
    '09:00 - 11:00',
    '11:00 - 13:00',
    '16:00 - 18:00',
    '18:00 - 20:00',
  ];

  EspacioDto? _espacioSeleccionado;
  DateTime _fechaSeleccionada = DateTime.now().add(const Duration(days: 1));
  String _franjaSeleccionada = franjasHorarias.first;
  int _asistentes = 1;
  String _actividad = '';
  final Set<String> _serviciosSeleccionadosIds = <String>{};
  String? _error;
  bool _guardando = false;
  ReservaDto? _reservaEditando;

  List<EspacioDto> get espacios => List.unmodifiable(_espacios);
  EspacioDto? get espacioSeleccionado => _espacioSeleccionado;
  DateTime get fechaSeleccionada => _fechaSeleccionada;
  String get franjaSeleccionada => _franjaSeleccionada;
  int get asistentes => (_asistentes <= espacioSeleccionado!.aforo)
      ? _asistentes
      : espacioSeleccionado!.aforo;
  String get actividad => _actividad;
  Set<String> get serviciosSeleccionadosIds =>
      Set<String>.unmodifiable(_serviciosSeleccionadosIds);
  List<ServicioExtraDto> get serviciosDisponibles =>
      _espacioSeleccionado?.serviciosDisponibles ?? const [];
  String? get error => _error;
  bool get guardando => _guardando;
  bool get esEdicion => _reservaEditando != null;
  bool get puedeConfirmar => motivoDisponibilidad == null;
  String? get motivoDisponibilidad => _buscarMotivoOcupacion();
  List<String> get franjasDisponibles {
    if (franjasHorarias.contains(_franjaSeleccionada)) return franjasHorarias;
    return [_franjaSeleccionada, ...franjasHorarias];
  }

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

  int costeServicioCentimos(ServicioExtraDto servicio) =>
      servicio.precioCentimos;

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

  String? _buscarMotivoOcupacion() {
    final EspacioDto? espacio = _espacioSeleccionado;
    if (espacio == null) return null;

    for (int indiceDia = 0; indiceDia < _cantidadDias; indiceDia++) {
      final DateTime fecha = _fechaSeleccionada.add(Duration(days: indiceDia));
      final ({DateTime inicio, DateTime fin}) tramo = _tramoDelDia(fecha);

      for (final ReservaDto reserva in _reservas) {
        if (reserva.espacioId != espacio.id ||
            reserva.id == _reservaEditando?.id ||
            reserva.codigoEstado == CodigoEstado.CAND) {
          continue;
        }

        final DateTime inicioReserva = DateTime.parse(reserva.inicioIso);
        final DateTime finReserva = DateTime.parse(reserva.finIso);
        if (inicioReserva.isBefore(tramo.fin) &&
            finReserva.isAfter(tramo.inicio)) {
          return 'No disponible: ya existe una reserva de '
              '"${reserva.actividad}" el ${_fechaTexto(fecha)}, '
              'de ${_horaTexto(inicioReserva)} a ${_horaTexto(finReserva)}.';
        }
      }

      for (final DisponibilidadDiaDto dia in _disponibilidad) {
        if (dia.espacioId != espacio.id || !_mismoDia(dia.fecha, fecha)) {
          continue;
        }
        for (final franja in dia.franja) {
          if (franja.disponible) continue;
          final DateTime inicioBloqueo = DateTime.parse(franja.inicioIso);
          final DateTime finBloqueo = DateTime.parse(franja.finIso);
          if (inicioBloqueo.isBefore(tramo.fin) &&
              finBloqueo.isAfter(tramo.inicio)) {
            return 'No disponible: el calendario del espacio bloquea el '
                '${_fechaTexto(fecha)} de ${_horaTexto(inicioBloqueo)} a '
                '${_horaTexto(finBloqueo)}.';
          }
        }
      }
    }
    return null;
  }

  ({DateTime inicio, DateTime fin}) _tramoDelDia(DateTime fecha) {
    if (_diaCompleto) {
      return (
        inicio: DateTime(fecha.year, fecha.month, fecha.day, 9),
        fin: DateTime(fecha.year, fecha.month, fecha.day, 17),
      );
    }

    final ({int hora, int minuto}) inicioHm = _parsearHora(
      _franjaSeleccionada.split('-').first,
      porDefectoHora: 9,
    );
    final List<String> partes = _franjaSeleccionada.split('-');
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
    if (!fin.isAfter(inicio)) fin = inicio.add(const Duration(hours: 2));
    return (inicio: inicio, fin: fin);
  }

  bool _mismoDia(DateTime uno, DateTime otro) =>
      uno.year == otro.year && uno.month == otro.month && uno.day == otro.day;

  String _fechaTexto(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  String _horaTexto(DateTime fecha) =>
      '${fecha.hour.toString().padLeft(2, '0')}:'
      '${fecha.minute.toString().padLeft(2, '0')}';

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

  void _cargarReservaParaEdicion(ReservaDto reserva) {
    final DateTime inicio = DateTime.parse(reserva.inicioIso);
    final DateTime fin = DateTime.parse(reserva.finIso);
    _fechaSeleccionada = DateTime(inicio.year, inicio.month, inicio.day);
    _cantidadDias =
        (DateTime(
                  fin.year,
                  fin.month,
                  fin.day,
                ).difference(_fechaSeleccionada).inDays +
                1)
            .clamp(1, 30);
    _actividad = reserva.actividad;
    _asistentes = reserva.asistentes.clamp(1, 50);

    if (inicio.hour == 9 &&
        inicio.minute == 0 &&
        fin.hour == 17 &&
        fin.minute == 0) {
      _diaCompleto = true;
    } else {
      _diaCompleto = false;
      final String franja = '${_horaTexto(inicio)} - ${_horaTexto(fin)}';
      _franjaSeleccionada = franja;
    }

    for (final servicio in reserva.serviciosContratados) {
      if (serviciosDisponibles.any(
        (opcion) => opcion.id == servicio.servicioId,
      )) {
        _serviciosSeleccionadosIds.add(servicio.servicioId);
      }
    }
  }

  void seleccionarEspacio(EspacioDto? espacio) {
    if (espacio == null) return;
    _espacioSeleccionado = espacio;
    _serviciosSeleccionadosIds.retainWhere(
      (id) => espacio.serviciosDisponibles.any((servicio) => servicio.id == id),
    );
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
    if (!serviciosDisponibles.any((servicio) => servicio.id == servicioId)) {
      return;
    }
    if (_serviciosSeleccionadosIds.contains(servicioId)) {
      _serviciosSeleccionadosIds.remove(servicioId);
    } else {
      _serviciosSeleccionadosIds.add(servicioId);
    }
    _error = null;
    notifyListeners();
  }

  Future<bool> crearReserva() async {
    final String? motivo = motivoDisponibilidad;
    if (motivo != null) {
      _error = motivo;
      notifyListeners();
      return false;
    }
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

      final String? motivoActualizado = motivoDisponibilidad;
      if (motivoActualizado != null) {
        _error = motivoActualizado;
        return false;
      }

      final ({String inicioIso, String finIso}) tramo = _calcularTramoIso();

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
        id:
            _reservaEditando?.id ??
            'res-${DateTime.now().millisecondsSinceEpoch}',
        espacioId: espacio.id,
        usuarioId: usuarioId!,
        actividad: actividadFinal,
        inicioIso: tramo.inicioIso,
        finIso: tramo.finIso,
        asistentes: _asistentes,
        codigoEstado: _reservaEditando?.codigoEstado ?? CodigoEstado.CONF,
        tarifaHoraCentimos: tarifaHoraCentimos,
        precioTotalCentimos: precioTotalCentimos,
        serviciosContratados: contratados,
        moneda: espacio.moneda,
      );

      final int indiceExistente = _reservas.indexWhere(
        (reserva) => reserva.id == _reservaEditando?.id,
      );
      if (indiceExistente == -1) {
        _reservas.add(nuevaReserva);
      } else {
        _reservas[indiceExistente] = nuevaReserva;
        _reservaEditando = nuevaReserva;
      }
      return true;
    } catch (error, stackTrace) {
      debugPrint('Error al crear la reserva: $error');
      debugPrint('$stackTrace');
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
    required ServicioExtraDto servicio,
    required int importeCentimos,
  }) {
    return ServicioContratadoDto(
      servicioId: servicio.id,
      nombre: servicio.nombre,
      precioCentimos: importeCentimos,
    );
  }

  ({String inicioIso, String finIso}) _calcularTramoIso() {
    final DateTime fechaFin = _fechaFinCalendario;
    final ({DateTime inicio, DateTime fin}) primerTramo = _tramoDelDia(
      _fechaSeleccionada,
    );
    final ({DateTime inicio, DateTime fin}) ultimoTramo = _tramoDelDia(
      fechaFin,
    );
    return (
      inicioIso: primerTramo.inicio.toIso8601String(),
      finIso: ultimoTramo.fin.toIso8601String(),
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
    return espacio.precioHoraCentimos;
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
