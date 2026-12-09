class Usuario {
  final String nombre;
  final String id;
  final String correo;
  final String contrasena;
  final String sexo;
  final DateTime? fnac;

  const Usuario({
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.id,
    required this.sexo,
    this.fnac,
  });
}
