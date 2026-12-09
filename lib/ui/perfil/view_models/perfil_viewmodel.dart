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
  bool _editando = false;
  String? _errorEdicion;

  bool get editando => _editando;
  String? get errorEdicion => _errorEdicion;

  DateTime? get fechaNacimiento => usuario?.fnac;
  String? get sexo => usuario?.sexo;

  String get fechaNacimientoFormateada {
    final DateTime? fecha = fechaNacimiento;
    if (fecha == null) return 'No indicada';
    final String d = fecha.day.toString().padLeft(2, '0');
    final String m = fecha.month.toString().padLeft(2, '0');
    final String a = fecha.year.toString();
    return '$d/$m/$a';
  }

  String get sexoFormateado {
    switch ((sexo ?? '').trim().toLowerCase()) {
      case 'masculino':
        return '👨 Masculino';
      case 'femenino':
        return '👩 Femenino';
      case 'otros':
        return '⚧️ Otros';
      default:
        return 'No especificado';
    }
  }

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

  void iniciarEdicion() {
    if (!estaLogueado) {
      _errorEdicion = 'Inicia sesión con una cuenta para editar el perfil.';
      notifyListeners();
      return;
    }
    _errorEdicion = null;
    _editando = true;
    notifyListeners();
  }

  void cancelarEdicion() {
    _errorEdicion = null;
    _editando = false;
    notifyListeners();
  }

  bool guardarPerfil({
    required String nombre,
    required String correo,
    DateTime? fechaNacimiento,
    String? sexo,
  }) {
    final String nombreLimpio = nombre.trim();
    final String correoLimpio = correo.trim();

    if (nombreLimpio.isEmpty) {
      _errorEdicion = 'El nombre no puede estar vacío.';
      notifyListeners();
      return false;
    }
    if (correoLimpio.isEmpty || !correoLimpio.contains('@')) {
      _errorEdicion = 'Introduce un correo electrónico válido.';
      notifyListeners();
      return false;
    }

    final Usuario? usuarioActual = usuario;
    if (usuarioActual == null) {
      _errorEdicion = 'Inicia sesión con una cuenta para editar el perfil.';
      notifyListeners();
      return false;
    }

    _errorEdicion = null;
    _editando = false;
    _sesion.actualizarUsuario(
      Usuario(
        id: usuarioActual.id,
        nombre: nombreLimpio,
        correo: correoLimpio,
        contrasena: usuarioActual.contrasena,
        sexo: sexo ?? '',
        fnac: fechaNacimiento,
      ),
    );
    return true;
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
