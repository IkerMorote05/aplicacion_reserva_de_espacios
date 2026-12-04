import 'package:aplicacion_reserva_espacios/data/models/espacio_dto.dart';
import 'package:aplicacion_reserva_espacios/data/models/reserva_dto.dart';
import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({
    SesionController? sesion,
    List<ReservaDto>? reservasIniciales,
  }) : _sesion = sesion ?? sesionController,
       _reservas = reservasIniciales ?? reservasDemo {
    _sesion.addListener(_onSesionCambiada);
  }

  final SesionController _sesion;
  final List<ReservaDto> _reservas;

  bool get estaLogueado => _sesion.estaLogueado;
  String? get usuarioId => _sesion.usuarioId;
  String get nombreUsuario => _sesion.usuarioActual?.nombre ?? 'Viajero';

  List<ReservaDto> get reservasUsuario {
    final String? idActual = usuarioId?.trim();
    if (!estaLogueado || idActual == null || idActual.isEmpty) {
      return const [];
    }

    return _reservas
        .where((reserva) => reserva.usuarioId.trim() == idActual)
        .toList();
  }

  String nombreEspacio(String espacioId) {
    for (final EspacioDto espacio in espaciosDemo) {
      if (espacio.id == espacioId) return espacio.nombre;
    }
    return 'Espacio reservado';
  }

  void cancelarReserva(ReservaDto reserva) {
    final bool eliminada = _reservas.remove(reserva);
    if (eliminada) notifyListeners();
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
