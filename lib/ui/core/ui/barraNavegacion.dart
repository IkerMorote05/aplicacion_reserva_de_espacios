import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';

import 'package:aplicacion_reserva_espacios/ui/core/ui/item_barra_runica.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Barranavegacion extends StatelessWidget {
  const Barranavegacion({
    super.key,
    this.id,
    this.indiceActual,
    this.onSeleccionar,
    this.destinos = destinosPorDefecto,
    this.rutas = rutasPorDefecto,
  });

  final String? id;
  final int? indiceActual;
  final ValueChanged<int>? onSeleccionar;
  final List<DestinoBarraRunica> destinos;
  final List<String> rutas;

  static const List<DestinoBarraRunica> destinosPorDefecto = [
    DestinoBarraRunica(
      etiqueta: 'Inicio',
      esTiwaz: false,
      colorActivo: TemaApp.azul,
    ),
    DestinoBarraRunica(
      etiqueta: 'Espacios',
      esTiwaz: true,
      colorActivo: TemaApp.azul,
    ),
    DestinoBarraRunica(
      etiqueta: 'Reservas',
      esTiwaz: false,
      colorActivo: TemaApp.ambar,
    ),
  ];

  static const List<String> rutasPorDefecto = [
    RutasApp.home,
    RutasApp.espacios,
    RutasApp.reservas,
  ];

  int _resolverIndiceActual(BuildContext context) {
    if (indiceActual != null) return indiceActual!;
    final String pathActual = GoRouterState.of(context).uri.path;

    for (int i = rutas.length - 1; i >= 0; i--) {
      final String ruta = rutas[i];
      if (ruta == '/' ? pathActual == '/' : pathActual.startsWith(ruta)) {
        return i;
      }
    }
    return 0;
  }

  void _irADestino(BuildContext context, int index) {
    if (onSeleccionar != null) {
      onSeleccionar!(index);
      return;
    }
    if (index < 0 || index >= rutas.length) return;

    final String rutaDestino = rutas[index];

    if (rutaDestino == RutasApp.reservas && !sesionController.estaLogueado) {
      sesionController.cerrarSesion();
      context.go(RutasApp.login);
      return;
    }

    final String pathActual = GoRouterState.of(context).uri.path;
    if (pathActual != rutaDestino) {
      context.go(rutaDestino);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double anchoPantalla = MediaQuery.sizeOf(context).width;
    final double paddingInferior = MediaQuery.paddingOf(context).bottom;
    final bool escritorio = anchoPantalla >= 720;
    final bool compacto = anchoPantalla < 360;
    final double altoContenido = escritorio ? 74 : 68;
    final int activo = _resolverIndiceActual(context);

    return Container(
      height: altoContenido + paddingInferior,
      decoration: BoxDecoration(
        color: TemaApp.fondoOscuro,
        border: const Border(top: BorderSide(color: TemaApp.borde, width: 1.2)),
        boxShadow: [
          const BoxShadow(
            color: Color(0xaa000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
          BoxShadow(
            color: TemaApp.azul.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: paddingInferior),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SizedBox(
              height: altoContenido,
              child: Row(
                children: [
                  for (int i = 0; i < destinos.length; i++)
                    Expanded(
                      child: ItemBarraRunica(
                        destino: destinos[i],
                        seleccionado: i == activo,
                        compacto: compacto,
                        onTap: () => _irADestino(context, i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
