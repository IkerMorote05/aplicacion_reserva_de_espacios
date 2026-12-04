import 'package:aplicacion_reserva_espacios/data/services/datos_demo.dart';
import 'package:aplicacion_reserva_espacios/data/services/datos_simulados_service.dart';
import 'package:flutter/foundation.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../domain/models/espacio.dart';

enum CategoriaEspacio { reuniones, talleres, celebraciones }

class HomeViewModel extends ChangeNotifier {
  final EspaciosRepository _repository;
  HomeViewModel({EspaciosRepository? repository})
    : _repository =
          repository ??
          EspaciosRepository(
            service: DatosSimuladosService(
              espacios: espaciosDemo,
              reservas: reservasDemo,
              usuarios: usuariosDemo,
              comentarios: comentariosDemo,
              disponibilidad: disponibilidadDemo,
            ),
          ) {
    cargar();
  }
  static const List<String> categorias = [
    'Todos',
    'Reuniones',
    'Talleres',
    'Celebraciones',
  ];
  static const Map<String, String?> _actividadPorCategoria = {
    'Todos': null,
    'Reuniones': 'reunion',
    'Talleres': 'taller',
    'Celebraciones': 'celebracion',
  };

  List<Espacio> _todos = const [];
  String _consulta = '';
  String _categoriaSeleccionada = 'Reuniones';

  String get consulta => _consulta;
  String get categoriaSeleccionada => _categoriaSeleccionada;

  void cargar() {
    _todos = _repository.obtenerTodos();
    notifyListeners();
  }

  void actualizarConsulta(String valor) {
    if (_consulta == valor) return;
    _consulta = valor;
    notifyListeners();
  }

  void seleccionarCategoria(String categoria) {
    if (!_actividadPorCategoria.containsKey(categoria)) return;
    if (_categoriaSeleccionada == categoria) return;
    _categoriaSeleccionada = categoria;

    notifyListeners();
  }

  List<Espacio> get espaciosFiltrados {
    final q = _consulta.trim().toLowerCase();
    final String? actividadCategoria =
        _actividadPorCategoria[_categoriaSeleccionada];

    return _todos.where((espacio) {
      final coincideTexto =
          q.isEmpty ||
          espacio.nombre.toLowerCase().contains(q) ||
          espacio.ubicacion.toLowerCase().contains(q);

      if (!coincideTexto) return false;
      if (actividadCategoria == null) return true;
      return espacio.actividades.any(
        (actividad) => _normalizarActividad(actividad) == actividadCategoria,
      );
    }).toList();
  }

  String _normalizarActividad(String actividad) => actividad
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u');
}
