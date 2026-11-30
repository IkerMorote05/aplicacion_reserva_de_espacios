import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:flutter/foundation.dart';

class EspacioDetalleViewModel extends ChangeNotifier {
  EspacioDetalleViewModel({
    required String espacioId,
    SesionController? sesion,
    List<dynamic>? espaciosDisponibles,
  }) : _espacioId = espacioId.trim(),
       _sesion = sesion ?? sesionController,
       _espacios = List<dynamic>.from(espaciosDisponibles ?? espaciosDemo) {
    _sesion.addListener(_onSesionCambiada);
    _cargarEspacio();
  }

  final String _espacioId;
  final SesionController _sesion;
  final List<dynamic> _espacios;

  dynamic _espacio;

  dynamic get espacio => _espacio;
  String get espacioId => _espacioId;
  bool get estaLogueado => _sesion.estaLogueado;
  bool get encontrado => _espacio != null;

  void _cargarEspacio() {
    if (_espacioId.isEmpty) {
      _espacio = _espacios.isNotEmpty ? _espacios.first : null;
      return;
    }

    for (final item in _espacios) {
      try {
        final dynamic id = (item as dynamic).id;
        if (id != null && id.toString().trim() == _espacioId) {
          _espacio = item;
          return;
        }
      } catch (_) {}
    }

    _espacio = _espacios.isNotEmpty ? _espacios.first : null;
  }

  String _leerCampo(List<dynamic Function()> lectores) {
    for (final fn in lectores) {
      try {
        final dynamic valor = fn();
        if (valor != null) {
          final String texto = valor.toString().trim();
          if (texto.isNotEmpty && texto.toLowerCase() != 'null') {
            return texto;
          }
        }
      } catch (_) {}
    }
    return '';
  }

  String get idResuelto {
    final String id = _leerCampo([() => (_espacio as dynamic).id]);
    return id.isNotEmpty ? id : _espacioId;
  }

  String get nombre {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).nombre,
      () => (_espacio as dynamic).titulo,
    ]);
    return valor.isNotEmpty ? valor : 'Espacio rúnico';
  }

  String get descripcion {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).descripcion,
      () => (_espacio as dynamic).detalle,
      () => (_espacio as dynamic).subtitulo,
    ]);
    return valor.isNotEmpty
        ? valor
        : 'Espacio acondicionado para reuniones, sesiones o encuentros con estética rúnica.';
  }

  String? get imagen {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).imagen,
      () => (_espacio as dynamic).imagenUrl,
      () => (_espacio as dynamic).urlImagen,
      () => (_espacio as dynamic).imagenAsset,
      () => (_espacio as dynamic).imagePath,
      () => (_espacio as dynamic).foto,
      () => (_espacio as dynamic).url,
      () => (_espacio as dynamic).rutaImagen,
      () {
        final dynamic lista = (_espacio as dynamic).imagenes;
        if (lista is List && lista.isNotEmpty) return lista.first;
        return null;
      },
    ]);
    return valor.isNotEmpty ? valor : null;
  }

  String get precioTexto {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).precioHora,
      () => (_espacio as dynamic).precio,
      () => (_espacio as dynamic).tarifa,
    ]);
    if (valor.isEmpty) return 'Consultar precio';
    if (valor.contains('€')) return valor;
    return '$valor € / turno';
  }

  String get capacidadTexto {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).capacidad,
      () => (_espacio as dynamic).aforo,
    ]);
    if (valor.isEmpty) return 'Aforo adaptable';
    if (valor.toLowerCase().contains('persona')) return valor;
    return '$valor personas';
  }

  String get ubicacionTexto {
    final String valor = _leerCampo([
      () => (_espacio as dynamic).ubicacion,
      () => (_espacio as dynamic).zona,
      () => (_espacio as dynamic).planta,
    ]);
    return valor.isNotEmpty ? valor : 'Salón principal';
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
