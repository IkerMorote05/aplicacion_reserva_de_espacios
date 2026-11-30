import 'package:aplicacion_reserva_espacios/data/mappers/usuario_mapper.dart';
import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({SesionController? sesion})
    : _sesion = sesion ?? sesionController;

  final SesionController _sesion;

  bool _cargando = false;
  String? _error;

  bool get cargando => _cargando;
  String? get error => _error;
  bool get estaLogueado => _sesion.estaLogueado;
  bool get esInvitado => _sesion.esInvitado;
  bool get tieneAcceso => _sesion.tieneAcceso;
  Usuario? get usuarioActual => _sesion.usuarioActual;

  Future<bool> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final String correoLimpio = correo.trim().toLowerCase();
    final String passLimpia = contrasena.trim();

    if (correoLimpio.isEmpty || passLimpia.isEmpty) {
      _error = 'Introduce tu correo y contraseña.';
      notifyListeners();
      return false;
    }

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 200));

      for (final dto in usuariosDemo) {
        if (dto.correo.trim().toLowerCase() == correoLimpio) {
          final Usuario usuario = dto.aUsuario();
          _sesion.iniciarSesion(usuario);
          _error = null;
          return true;
        }
      }

      _error = 'No existe ninguna cuenta con ese correo.';
      return false;
    } catch (_) {
      _error = 'No se pudo iniciar sesión. Inténtalo de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void iniciarSesionDemo() {
    if (usuariosDemo.isNotEmpty) {
      _sesion.iniciarSesion(usuariosDemo.first.aUsuario());
      _error = null;
      notifyListeners();
    }
  }

  void entrarComoInvitado() {
    _sesion.entrarComoInvitado();
    _error = null;
    notifyListeners();
  }

  void cerrarSesion() {
    _sesion.cerrarSesion();
    _error = null;
    notifyListeners();
  }
}
