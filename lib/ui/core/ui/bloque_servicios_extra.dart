import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/tarjeta_seccion_reserva.dart';
import 'package:flutter/material.dart';

class ServicioExtraVisual {
  const ServicioExtraVisual({
    required this.id,
    required this.nombre,
    required this.precio,
  });

  final String id;
  final String nombre;
  final String precio;
}

class BloqueServiciosExtra extends StatelessWidget {
  const BloqueServiciosExtra({
    super.key,
    required this.servicios,
    required this.seleccionadosIds,
    required this.onAlternar,
  });

  final List<ServicioExtraVisual> servicios;
  final Set<String> seleccionadosIds;
  final ValueChanged<String> onAlternar;

  @override
  Widget build(BuildContext context) {
    return TarjetaSeccionReserva(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: false,
                tamano: 15,
              ),
              SizedBox(width: 8),
              Text(
                'SERVICIOS EXTRA',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...servicios.map((servicio) {
            final bool marcada = seleccionadosIds.contains(servicio.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: marcada ? TemaApp.fondoOscuro : TemaApp.superficie,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onAlternar(servicio.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: marcada ? TemaApp.ambar : TemaApp.borde,
                        width: marcada ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          marcada
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: marcada
                              ? TemaApp.ambar
                              : TemaApp.textoSecundario,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            servicio.nombre,
                            style: TextStyle(
                              fontFamily: TemaApp.fuente,
                              color: TemaApp.tinta,
                              fontSize: 13,
                              fontWeight: marcada
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          servicio.precio,
                          style: const TextStyle(
                            fontFamily: TemaApp.fuente,
                            color: TemaApp.ambar,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
