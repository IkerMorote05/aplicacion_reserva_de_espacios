import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel({SesionController? sesion})
    : _sesion = sesion ?? sesionController {
    _sesion.addListener(_onSesionCambiada);
  }

  final SesionController _sesion;

  Usuario? get usuario => _sesion.usuarioActual;
  bool get estaLogueado => _sesion.estaLogueado;
  bool get esInvitado => _sesion.esInvitado;
  String get iniciales => _sesion.iniciales;

  String get nombre {
    final Usuario? u = usuario;
    if (u == null) return esInvitado ? 'Invitado' : 'Usuario';
    final String valor = u.nombre.trim();
    return valor.isEmpty ? 'Usuario' : valor;
  }

  String get correo {
    final Usuario? u = usuario;
    if (u == null) return 'Sin cuenta vinculada';
    final String valor = u.correo.trim();
    return valor.isEmpty ? 'Correo no disponible' : valor;
  }

  String get idUsuario {
    final Usuario? u = usuario;
    if (u == null || u.id.trim().isEmpty) return '—';
    return u.id;
  }

  void cerrarSesion() {
    _sesion.cerrarSesion();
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
