class UsuarioDto {
  final String id;
  final String nombre;
  final String correo;
  final String contrasena;
  final String sexo;
  final DateTime? fnac;

  const UsuarioDto({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.sexo,
    this.fnac,
  });
}
