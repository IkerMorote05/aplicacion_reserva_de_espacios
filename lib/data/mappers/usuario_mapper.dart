import 'package:aplicacion_reserva_espacios/data/models/usuario_dto.dart'; // Ajusta a tu ruta real
import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';

extension UsuarioDtoMapper on UsuarioDto {
  Usuario aUsuario() {
    return Usuario(
      id: id,
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
      sexo: sexo,
      fnac: fnac, // Cámbialo a `email` si tu DTO usa `email`
    );
  }
}
