class RutasApp {
  RutasApp._();

  static const String login = '/';
  static const String home = '/home';
  static const String perfil = '/perfil';
  static const String crear = '/crear';
  static const String nuevaReserva = '/nueva-reserva';
  static const String espacios = '/espacios';
  static const String detalleEspacio = '/espacios/:id';
  static const String reservas = '/reservas';
  static String rutaDetalleEspacio(String id) => '/espacios/$id';

  static String rutaNuevaReserva({String? espacioId}) {
    final String limpio = (espacioId ?? '').trim();
    if (limpio.isEmpty) return nuevaReserva;
    return '$nuevaReserva?espacioId=${Uri.encodeComponent(limpio)}';
  }
}
