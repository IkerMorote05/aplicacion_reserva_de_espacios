import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({
    SesionController? sesion,
    List<dynamic>? reservasIniciales,
  }) : _sesion = sesion ?? sesionController,
       _reservas = List<dynamic>.from(reservasIniciales ?? reservasDemo) {
    _sesion.addListener(_onSesionCambiada);
  }

  final SesionController _sesion;
  final List<dynamic> _reservas;

  bool get estaLogueado => _sesion.estaLogueado;
  String? get usuarioId => _sesion.usuarioId;
  String get nombreUsuario => _sesion.usuarioActual?.nombre ?? 'Viajero';

  List<dynamic> get reservasUsuario {
    final String? idActual = usuarioId?.trim();
    if (!estaLogueado || idActual == null || idActual.isEmpty) {
      return const [];
    }

    return _reservas.where((reserva) {
      try {
        final dynamic prop = (reserva as dynamic).usuarioId;
        if (prop != null && prop.toString().trim() == idActual) {
          return true;
        }
      } catch (_) {}

      try {
        final dynamic prop = (reserva as dynamic).idUsuario;
        if (prop != null && prop.toString().trim() == idActual) {
          return true;
        }
      } catch (_) {}

      return false;
    }).toList();
  }

  void cancelarReserva(dynamic reserva) {
    final bool eliminada = _reservas.remove(reserva);
    if (eliminada) {
      reservasDemo.remove(reserva);
      notifyListeners();
    }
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
