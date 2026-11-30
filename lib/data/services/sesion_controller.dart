import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class SesionController extends ChangeNotifier {
  Usuario? _usuarioActual;
  bool _esInvitado = false;

  Usuario? get usuarioActual => _usuarioActual;
  String? get usuarioId => _usuarioActual?.id;
  bool get estaLogueado => _usuarioActual != null;
  bool get esInvitado => _esInvitado;

  /// Devuelve 'I' si es invitado, o hasta 2 iniciales del nombre del usuario.
  String get iniciales {
    if (!estaLogueado || _usuarioActual == null) return 'I';

    final List<String> partes = _usuarioActual!.nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (partes.isEmpty) return 'U';
    if (partes.length == 1) {
      return partes.first[0].toUpperCase();
    }
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  /// Devuelve `true` si tiene cuenta activa o si navega como invitado.
  bool get tieneAcceso => estaLogueado || _esInvitado;

  void iniciarSesion(Usuario usuario) {
    _usuarioActual = usuario;
    _esInvitado = false;
    notifyListeners();
  }

  void entrarComoInvitado() {
    _usuarioActual = null;
    _esInvitado = true;
    notifyListeners();
  }

  void actualizarUsuario(Usuario usuario) {
    _usuarioActual = usuario;
    notifyListeners();
  }

  void cerrarSesion() {
    if (_usuarioActual == null && !_esInvitado) return;
    _usuarioActual = null;
    _esInvitado = false;
    notifyListeners();
  }
}

final SesionController sesionController = SesionController();
