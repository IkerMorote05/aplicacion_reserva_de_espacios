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

  static String rutaNuevaReserva({String? espacioId, String? reservaId}) {
    final Map<String, String> parametros = {};
    final String espacioLimpio = (espacioId ?? '').trim();
    final String reservaLimpia = (reservaId ?? '').trim();
    if (espacioLimpio.isNotEmpty) parametros['espacioId'] = espacioLimpio;
    if (reservaLimpia.isNotEmpty) parametros['reservaId'] = reservaLimpia;
    if (parametros.isEmpty) return nuevaReserva;
    return '$nuevaReserva?${Uri(queryParameters: parametros).query}';
  }
}
