import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TarjetaEspacioRunica extends StatelessWidget {
  const TarjetaEspacioRunica({
    super.key,
    required this.espacioId,
    required this.nombre,
    required this.precioTexto,
    this.subtitulo,
  });

  final String espacioId;
  final String nombre;
  final String precioTexto;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const InsigniaRunicaEspacio(
                color: TemaApp.azul,
                esTiwaz: true,
                tamano: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: const TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.tinta,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitulo != null && subtitulo!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitulo!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: TemaApp.fuente,
                          color: TemaApp.textoSecundario,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Al pulsar el precio -> va al formulario de reserva con el espacio
              Material(
                color: TemaApp.fondoOscuro,
                borderRadius: BorderRadius.circular(11),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.go(
                    RutasApp.rutaNuevaReserva(espacioId: espacioId),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: TemaApp.ambar.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Text(
                      precioTexto,
                      style: const TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            // Al pulsar "Ver detalles" -> va a la vista de detalle del espacio
            child: TextButton.icon(
              onPressed: () =>
                  context.go(RutasApp.rutaDetalleEspacio(espacioId)),
              style: TextButton.styleFrom(foregroundColor: TemaApp.azul),
              icon: const Icon(Icons.visibility_outlined, size: 17),
              label: const Text(
                'Ver detalles',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
