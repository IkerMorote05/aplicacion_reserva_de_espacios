import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../../domain/models/usuario.dart';

class LoginViewmodel extends ChangeNotifier {
  LoginViewmodel({required UsuariosRepository service})
    : service = service,
      usuarios = List.unmodifiable(service.obtenerTodos());

  final UsuariosRepository service;
  final List<Usuario> usuarios;

  String _nombre = '';
  String _correo = '';
  String _contrasena = '';
  String? _error;

  String get nombre => _nombre;
  String get correo => _correo;
  String get contrasena => _contrasena;
  String? get error => _error;

  void actualizarNombre(String valor) {
    _nombre = valor;
    if (_error != null) _error = null;
    notifyListeners();
  }

  void actualizarCorreo(String valor) {
    _correo = valor;
    if (_error != null) _error = null;
    notifyListeners();
  }

  void actualizarContrasena(String valor) {
    _contrasena = valor;
    if (_error != null) _error = null;
    notifyListeners();
  }

  void entrarComoInvitado() {
    _error = null;
    sesionController.entrarComoInvitado();
    notifyListeners();
  }

  String? validarNombre(String? valor) => (valor ?? '').trim().length < 2
      ? 'Introduce al menos dos caracteres'
      : null;

  String? validarCorreo(String? valor) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((valor ?? '').trim())
      ? null
      : 'Introduce un correo con formato nombre@dominio.ext';

  String? validarContrasena(String? valor) => (valor ?? '').trim().length < 2
      ? 'Introduce al menos dos caracteres para la contraseña'
      : null;

  Usuario? login() {
    final String nombreLimpio = _nombre.trim();
    final String correoLimpio = _correo.trim();
    final String contrasenaLimpia = _contrasena.trim();

    if (validarNombre(nombreLimpio) != null ||
        validarCorreo(correoLimpio) != null) {
      _error = 'Revisa el nombre o el correo';
      notifyListeners();
      return null;
    }
    if (validarContrasena(contrasenaLimpia) != null) {
      _error = 'Revisa la contraseña';
      notifyListeners();
      return null;
    }

    final Usuario? usuario = service.obtenerUsuario(
      nombreLimpio,
      correoLimpio,
      contrasenaLimpia,
    );

    if (usuario == null) {
      _error = 'No hay un usuario de ejemplo con ese nombre y correo';
      notifyListeners();
      return null;
    }

    _error = null;
    sesionController.iniciarSesion(usuario);
    notifyListeners();
    return usuario;
  }
}
